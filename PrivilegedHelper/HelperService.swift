import Foundation

class PrivilegedHelperInstaller {

    static func installHelper() -> Bool {
        print("Helper tool installation requires administrator privileges.")
        print("Please use 'sudo' to install the helper tool manually.")
        return false
    }

    static func uninstallHelper() -> Bool {
        print("Helper tool uninstallation requires administrator privileges.")
        print("Please use 'sudo' to uninstall the helper tool manually.")
        return false
    }
}