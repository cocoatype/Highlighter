//  Created by Geoff Pado on 12/24/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

import Testing

/// Contains the suites that create auto-redactors. They run one at a time,
/// because every auto-redactor responds to the settings notifications that
/// `AutoRedactorTests` posts.
@Suite(.serialized)
enum AutoRedactionTests {}
