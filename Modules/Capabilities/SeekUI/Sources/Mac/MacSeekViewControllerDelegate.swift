//  Created by Geoff Pado on 12/25/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

#if os(macOS)
/// Responds to what the user does in the Find bar.
@MainActor
public protocol MacSeekViewControllerDelegate: AnyObject {
    func seekTextDidChange(_ text: String)

    /// The user wants to redact the matches.
    func seekDidFinish()

    /// The user wants to stop searching, without redacting anything.
    func seekDidCancel()
}
#endif
