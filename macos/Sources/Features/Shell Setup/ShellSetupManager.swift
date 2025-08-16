import Foundation
import os

/// Manages the first-run shell setup experience for Lumix
class ShellSetupManager {
    static let shared = ShellSetupManager()
    private static let logger = Logger(subsystem: "com.lumix.terminal", category: "ShellSetup")
    
    private let lumixHome = FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent(".lumix")
    private let setupCompleteMarker = FileManager.default.homeDirectoryForCurrentUser
        .appendingPathComponent(".lumix/.setup-complete")
    
    /// Check if setup has already been completed
    var isSetupComplete: Bool {
        FileManager.default.fileExists(atPath: setupCompleteMarker.path)
    }
    
    /// Check if user has opted out of automatic setup
    var isSetupDisabled: Bool {
        UserDefaults.standard.bool(forKey: "LumixDisableShellSetup")
    }
    
    /// Perform first-run setup if needed
    func performSetupIfNeeded(config: Lumix.Config) {
        guard !isSetupComplete && !isSetupDisabled else { return }
        
        // Check if bundled setup is enabled in config
        if let setupEnabled = config.lumixBundledSetup, !setupEnabled {
            Self.logger.info("Bundled shell setup disabled by configuration")
            return
        }
        
        // Find the setup script in the app bundle
        guard let setupScriptURL = Bundle.main.url(forResource: "setup-lumix-shell", withExtension: "sh") else {
            Self.logger.error("Setup script not found in bundle")
            return
        }
        
        Self.logger.info("Performing first-run shell setup")
        
        DispatchQueue.global(qos: .background).async {
            self.runSetupScript(at: setupScriptURL)
        }
    }
    
    private func runSetupScript(at url: URL) {
        let task = Process()
        task.executableURL = URL(fileURLWithPath: "/bin/bash")
        task.arguments = [url.path]
        
        let pipe = Pipe()
        task.standardOutput = pipe
        task.standardError = pipe
        
        do {
            try task.run()
            task.waitUntilExit()
            
            if task.terminationStatus == 0 {
                Self.logger.info("Shell setup completed successfully")
                
                // Show notification to user
                DispatchQueue.main.async {
                    self.showSetupCompleteNotification()
                }
            } else {
                Self.logger.error("Shell setup failed with exit code: \\(task.terminationStatus)")
            }
        } catch {
            Self.logger.error("Failed to run setup script: \\(error)")
        }
    }
    
    private func showSetupCompleteNotification() {
        #if os(macOS)
        let notification = NSUserNotification()
        notification.title = "Lumix Terminal Setup Complete"
        notification.informativeText = "Your shell has been enhanced with Powerlevel10k and plugins. Restart your shell to see the changes!"
        notification.soundName = NSUserNotificationDefaultSoundName
        
        NSUserNotificationCenter.default.deliver(notification)
        #endif
    }
    
    /// Allow user to manually trigger setup
    func triggerManualSetup() {
        guard let setupScriptURL = Bundle.main.url(forResource: "setup-lumix-shell", withExtension: "sh") else {
            Self.logger.error("Setup script not found in bundle")
            return
        }
        
        // Remove the marker file to allow re-setup
        try? FileManager.default.removeItem(at: setupCompleteMarker)
        
        runSetupScript(at: setupScriptURL)
    }
    
    /// Disable automatic setup
    func disableAutomaticSetup() {
        UserDefaults.standard.set(true, forKey: "LumixDisableShellSetup")
    }
}