import CoreServices
import Foundation
import ServiceManagement

enum LoginItemRegistration {
    static func registerOnFirstLaunch() {
        let defaults = UserDefaults.standard
        let registrationKey = "DidSetUpLoginItem"
        guard !defaults.bool(forKey: registrationKey) else { return }

        let bundleURL = Bundle.main.bundleURL.resolvingSymlinksInPath()
        let applicationsFolders = FileManager.default.urls(
            for: .applicationDirectory,
            in: [.localDomainMask, .userDomainMask]
        )
        guard bundleURL.pathExtension == "app", applicationsFolders.contains(where: {
            $0.resolvingSymlinksInPath().path == bundleURL.deletingLastPathComponent().path
        }) else { return }

        let didRegister: Bool
        if #available(macOS 13.0, *) {
            didRegister = registerMainApp()
        } else {
            didRegister = registerMontereyLoginItem(bundleURL)
        }
        if didRegister {
            defaults.set(true, forKey: registrationKey)
        }
    }

    @available(macOS 13.0, *)
    private static func registerMainApp() -> Bool {
        let service = SMAppService.mainApp
        do {
            switch service.status {
            case .enabled, .requiresApproval:
                break
            case .notRegistered, .notFound:
                // macOS can report .notFound before the first registration.
                try service.register()
            @unknown default:
                return false
            }
            if service.status == .requiresApproval {
                NSLog("ChatGPTTouchBar: approve the login item in System Settings")
            }
            return true
        } catch {
            NSLog("ChatGPTTouchBar: login item registration failed: %@", error.localizedDescription)
            return false
        }
    }

    private static func registerMontereyLoginItem(_ bundleURL: URL) -> Bool {
        let list = LSSharedFileListCreate(nil, kLSSharedFileListSessionLoginItems.takeUnretainedValue(), nil)
        guard let list = list?.takeRetainedValue() else {
            NSLog("ChatGPTTouchBar: could not open the macOS login items list")
            return false
        }

        // Inserting an existing URL moves the entry to the end of the list.
        let items = LSSharedFileListCopySnapshot(list, nil)?.takeRetainedValue() as? [LSSharedFileListItem]
        let flags = LSSharedFileListResolutionFlags(
            kLSSharedFileListNoUserInteraction | kLSSharedFileListDoNotMountVolumes
        )
        if items?.contains(where: { item in
            let url = LSSharedFileListItemCopyResolvedURL(item, flags, nil)?.takeRetainedValue() as URL?
            return url?.resolvingSymlinksInPath().path == bundleURL.path
        }) == true {
            return true
        }

        let item = LSSharedFileListInsertItemURL(
            list, kLSSharedFileListItemLast.takeUnretainedValue(), nil, nil, bundleURL as CFURL, nil, nil
        )
        if item == nil {
            NSLog("ChatGPTTouchBar: could not add the app to the macOS login items list")
        }
        return item != nil
    }
}
