import AppKit
import ChatGPTTouchBarCore

final class AppDelegate: NSObject, NSApplicationDelegate {
    private let touchBarController = TouchBarController()
    private let refreshInterval: TimeInterval = 30
    private var monitor: FrontmostAppMonitor?
    private var refreshTimer: Timer?
    private var frontmostTargetPID: pid_t?
    private var targetGeneration = 0
    private var isRefreshing = false

    func applicationDidFinishLaunching(_ notification: Notification) {
        UserDefaults.standard.set(false, forKey: "DFRSystemModalShowsCloseBox")
        LoginItemRegistration.registerOnFirstLaunch()
        let monitor = FrontmostAppMonitor(
            targetTokens: targetApplicationTokens(),
            targetWebHosts: targetWebHosts()
        ) { [weak self] targetPID in
            self?.handleTargetChange(targetPID)
        }
        self.monitor = monitor
        monitor.start()
    }

    func applicationWillTerminate(_ notification: Notification) {
        stopRefreshing()
        touchBarController.hide()
    }

    private func handleTargetChange(_ targetPID: pid_t?) {
        guard targetPID != frontmostTargetPID else { return }
        frontmostTargetPID = targetPID
        targetGeneration += 1
        stopRefreshing()
        touchBarController.hide()
        guard targetPID != nil else { return }

        touchBarController.showLoading()
        startRefreshing()
    }

    private func startRefreshing() {
        refresh()
        refreshTimer = Timer.scheduledTimer(withTimeInterval: refreshInterval, repeats: true) { [weak self] _ in
            self?.refresh()
        }
        refreshTimer?.tolerance = 3
    }

    private func stopRefreshing() {
        refreshTimer?.invalidate()
        refreshTimer = nil
    }

    private func refresh() {
        guard frontmostTargetPID != nil, !isRefreshing else { return }
        guard let client = CodexAppServerClient() else {
            touchBarController.showUnavailable("codex not found")
            return
        }
        isRefreshing = true
        let generation = targetGeneration
        DispatchQueue.global(qos: .utility).async { [weak self] in
            let result = Result { try client.fetchUsage() }
            DispatchQueue.main.async {
                self?.finishRefresh(result, generation: generation)
            }
        }
    }

    private func finishRefresh(_ result: Result<UsageSnapshot, Error>, generation: Int) {
        isRefreshing = false
        guard frontmostTargetPID != nil else { return }
        guard generation == targetGeneration else {
            refresh()
            return
        }

        switch result {
        case .success(let snapshot):
            touchBarController.update(snapshot)
        case .failure(let error):
            touchBarController.showUnavailable("usage unavailable")
            NSLog("ChatGPTTouchBar: refresh failed: %@", error.localizedDescription)
        }
    }

    private func targetApplicationTokens() -> Set<String> {
        let raw = ProcessInfo.processInfo.environment["CHATGPT_TOUCHBAR_TARGET_APPS"]
            ?? "ChatGPT,Codex,com.openai.codex"
        return Set(
            raw.split(separator: ",")
                .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
                .filter { !$0.isEmpty }
        )
    }

    private func targetWebHosts() -> Set<String> {
        let raw = ProcessInfo.processInfo.environment["CHATGPT_TOUCHBAR_TARGET_WEB_HOSTS"]
            ?? "chatgpt.com,chat.openai.com"
        return Set(
            raw.split(separator: ",")
                .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
                .filter { !$0.isEmpty }
        )
    }
}
