import XCTest
@testable import ChatGPTTouchBarCore

final class CodexExecutableDiscoveryTests: XCTestCase {
    func testFindsCurrentBundledLauncherBeforeLegacyExecutable() {
        let current = "/Applications/ChatGPT.app/Contents/Resources/codex-cli/bin/codex"
        let legacy = "/Applications/ChatGPT.app/Contents/Resources/codex"
        XCTAssertEqual(find([current, legacy]), current)
    }

    func testFindsNestedCLIAndLegacyLayouts() {
        for root in ["/Applications", "/test/Applications"] {
            for app in ["ChatGPT", "Codex"] {
                for suffix in [
                    "codex-cli/bin/codex",
                    "codex-cli/CodexCLI.app/Contents/MacOS/codex",
                    "codex"
                ] {
                    let path = "\(root)/\(app).app/Contents/Resources/\(suffix)"
                    XCTAssertEqual(find([path]), path)
                }
            }
        }
    }

    func testExplicitOverrideHasPriority() {
        let override = "/custom/codex"
        let bundled = "/Applications/ChatGPT.app/Contents/Resources/codex-cli/bin/codex"
        XCTAssertEqual(find([override, bundled], environment: [
            "CHATGPT_TOUCHBAR_CODEX_BINARY": override
        ]), override)
    }

    func testFallsBackToCLIPathAndRejectsNonExecutableFiles() {
        XCTAssertEqual(find(["/custom/bin/codex"], environment: [
            "PATH": "/missing:/custom/bin"
        ]), "/custom/bin/codex")
        XCTAssertNil(find([]))
    }

    private func find(_ executables: Set<String>, environment: [String: String] = [:]) -> String? {
        CodexAppServerClient.findCodexExecutable(
            environment: environment,
            userApplications: "/test/Applications",
            isExecutable: { executables.contains($0) }
        )?.path
    }
}
