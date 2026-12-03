## ZeroBounce iOS SDK
This SDK contains methods for interacting easily with ZeroBounce API.
More information about ZeroBounce you can find in the [official documentation](https://www.zerobounce.net/docs/).


## Security

- Keep API keys on a trusted server. Do not embed them in mobile apps or browser JavaScript that untrusted users can inspect.
- Custom API base URLs (when supported) must use `https://`. Do not pass end-user-controlled hosts into those settings. A base URL with user information (`@`), a query or fragment (`?`, `#`), a backslash, whitespace, a control or invisible character, invalid UTF-8, a non-ASCII character or `%` in the host, or an encoded slash or dot segment in the path is refused: every call built on it fails before anything is sent, and the error does not quote the URL.
- Request URLs include `api_key` as a query parameter (ZeroBounce API contract). Do not log full request URLs or enable payload debug logging in production.

### Installation
The SDK needs iOS 15.0 or later (Mac Catalyst 15.0 or later with Swift Package Manager).

CI builds with the iOS 15 deployment target, but it runs the tests on Mac Catalyst (a runner with an iOS 15 simulator runtime is not available), so the tests do not run on an iOS 15 device or simulator.

#### Swift Package Manager
In Xcode, choose **File → Add Package Dependencies…**, enter
`https://github.com/zerobounce/zero-bounce-ios-sdk` and add the **ZeroBounceSDK**
library to your target. In a `Package.swift` (Swift tools 5.5 or later):

```
dependencies: [
    .package(url: "https://github.com/zerobounce/zero-bounce-ios-sdk", from: "3.0.0")
],
targets: [
    .target(name: "YourApp", dependencies: [
        .product(name: "ZeroBounceSDK", package: "zero-bounce-ios-sdk")
    ])
]
```

#### CocoaPods
Add the pod to your Podfile
```pod 'ZeroBounceSDK' ```
and run 
```pod install```

## USAGE
Import the SDK in your file:
```swift
import ZeroBounceSDK
``` 

Initialize the SDK with your api key and preferred api:
```swift 
ZeroBounceSDK.shared.initialize(apiKey: "<YOUR_API_KEY>", apiBaseUrl: .API_DEFAULT_URL)
```

`initialize` returns `false` (the result is discardable) when it refuses a key. It refuses a key with surrounding whitespace or control characters; one with U+00A0, U+2028 or U+3000 anywhere; one with any of U+180B through U+180F anywhere; one with U+2000 through U+200A, U+2029, U+202F, U+205F or U+1680 in the middle; one with an invisible character anywhere (any Unicode Default_Ignorable_Code_Point, such as U+200B or a variation selector; a Hangul filler U+115F, U+1160, U+3164 or U+FFA0; U+2800; U+FFFD); and one made only of combining marks. An ordinary space (U+0020) in the middle of a key is allowed. The SDK is then uninitialized, and every call fails with `ZBError.notInitialized`, even if an earlier `initialize` had set a key. `ZeroBounceWarmup.initialize(apiKey:)` also returns `false` and clears the key, but Warmup calls then fail with `ZBError.decodeError`, whose message is `The Warmup API is not initialized. Please call ZeroBounceWarmup.shared.initialize(apiKey:) first`. They do not use `ZBError.notInitialized`.

## Examples
Then you can use any of the SDK methods, for example:
* ##### Validate an email address
```swift
let email = "<EMAIL_ADDRESS>"   // The email address you want to validate
let ipAddress = "127.0.0.1"     // The IP Address the email signed up from (Optional)

ZeroBounceSDK.shared.validate(email: email, ipAddress: ipAddress) { result in
    switch result {
    case .Success(let response):
        NSLog("validate success response=\(response)")
    case .Failure(let error):
        NSLog("validate failure error=\(String(describing: error))")
        switch error as? ZBError {
        case .notInitialized:
            // No API key, or an empty one: nothing was sent.
            break
        case .decodeError(let messages):
            // An argument rejected before the request was sent.
            NSLog("messages=\(messages)")
        case .httpError(let message, let statusCode):
            // An error the API reported, with its HTTP status: a 4xx/5xx, or
            // an HTTP 200 whose body was an error (such as an invalid key),
            // "success": false, empty, an HTML page, or a body that is not
            // the call's answer (not JSON, or JSON of another shape).
            NSLog("HTTP \(statusCode): \(message)")
        default:
            break
        }
    }
}
```

* ##### Validate up to 100 email addresses using Batch Email Validator
```swift
// The email addresses you want to validate
let emails = [ 
    ["email_address": "<EMAIL_ADDRESS_1>"], 
    ["email_address": "<EMAIL_ADDRESS_2>", "ip_address": "127.0.0.1"]
] 

ZeroBounceSDK.shared.validateBatch(emails: emails) { result in
    switch result {
    case .Success(let response):
        NSLog("validate success response=\(response)")
    case .Failure(let error):
        NSLog("validate failure error=\(String(describing: error))")
    }
}
```

* ##### Find the email based on a given domain name or company name
```swift
let domain = "<DOMAIN_NAME>" // The domain name for which to find the email format
let companyName = "<COMPANY_NAME>" // The company name for which to find the email format
let firstName = "<FIRST_NAME>" // The first name whose email format is being searched (Optional)
let middleName = "<MIDDLE_NAME>" // The middle name whose email format is being searched (Optional)
let lastName = "<LAST_NAME>" // The last name whose email format is being searched (Optional)

// All three names are optional individually, but at least one is needed: a
// search by last name alone is fine. With none of them, /guessformat is the
// domain search, so use findDomain instead and findEmail says so.
ZeroBounceSDK.shared.findEmail(domain: domain, lastName: lastName) { _ in }

ZeroBounceSDK.shared.findEmail(
    domain: domain,
    firstName: firstName,
    middleName: middleName,
    lastName: lastName
) { result in
    switch result {
    case .Success(let response):
        NSLog("guessFormat success response=\(response)")
    case .Failure(let error):
        NSLog("guessFormat failure error=\(String(describing: error))")
    }
}

ZeroBounceSDK.shared.findEmail(
    companyName: companyName,
    firstName: firstName,
    middleName: middleName,
    lastName: lastName
) { result in
    switch result {
    case .Success(let response):
        NSLog("guessFormat success response=\(response)")
    case .Failure(let error):
        NSLog("guessFormat failure error=\(String(describing: error))")
    }
}
```

* ##### Find the domain based on a given domain name or company name
```swift
let domain = "<DOMAIN_NAME>" // The domain name for which to find the email format
let companyName = "<COMPANY_NAME>" // The company name for which to find the email format

ZeroBounceSDK.shared.findDomain(
    domain: domain
) { result in
    switch result {
    case .Success(let response):
        NSLog("guessFormat success response=\(response)")
    case .Failure(let error):
        NSLog("guessFormat failure error=\(String(describing: error))")
    }
}

ZeroBounceSDK.shared.findDomain(
    companyName: companyName
) { result in
    switch result {
    case .Success(let response):
        NSLog("guessFormat success response=\(response)")
    case .Failure(let error):
        NSLog("guessFormat failure error=\(String(describing: error))")
    }
}
```

* ##### Check how many credits you have left on your account
```swift
ZeroBounceSDK.shared.getCredits() { result in
    switch result {
    case .Success(let response):
        NSLog("getCredits success response=\(response)")
        let credits = response.credits
    case .Failure(let error):
        NSLog("getCredits failure error=\(String(describing: error))")
    }
}
```

* ##### Check if your email inbox has been active in the past 30, 60, 90, 180, 365, 730 or 1095 days
```swift
let email = "<EMAIL_ADDRESS>"   // The email address you want to check

ZeroBounceSDK.shared.getActivityData(email: email) { result in
    switch result {
    case .Success(let response):
        NSLog("getActivityData success response=\(response)")
    case .Failure(let error):
        NSLog("getActivityData failure error=\(String(describing: error))")
    }
}
```

* ##### Check your API usage for a given period of time
```swift
let startDate = Date();    // The start date of when you want to view API usage
let endDate = Date();      // The end date of when you want to view API usage

ZeroBounceSDK.shared.getApiUsage(startDate: startDate, endDate: endDate) { result in
    switch result {
    case .Success(let response):
        NSLog("getApiUsage success response=\(response)")
    case .Failure(let error):
        NSLog("getApiUsage failure error=\(String(describing: error))")
    }
}
```

* ##### The sendfile API allows user to send a file for bulk email validation
```swift
let filePath = "<FILE_PATH>";       // Path to the local csv or txt file
let emailAddressColumn = 3;         // The index of "email" column in the file. Index starts at 1
let firstNameColumn = 3;            // The index of "first name" column in the file
let lastNameColumn = 3;             // The index of "last name" column in the file
let genderColumn = 3;               // The index of "gender" column in the file
let ipAddressColumn = 3;            // The index of "IP address" column in the file
let hasHeaderRow = true;            // If this is `true` the first row is considered as table headers
let returnUrl = "https://domain.com/called/after/processing/request";
// Optional; when nil it is not sent and the API removes duplicates. If more than 50% of the rows are
// duplicates and this is true, the API answers HTTP 400 instead of accepting the file.
let removeDuplicate: Bool? = false
// Optional: request phase 2 (catch-all) after phase 1 when Verify+ rules apply — see [v2 send file](https://www.zerobounce.net/docs/email-validation-api-quickstart/v2-send-file)
let allowPhase2: Bool? = true

ZeroBounceSDK.shared.sendFile(
    filePath: filePath,
    emailAddressColumn: emailAddressColumn,
    returnUrl: returnUrl,
    firstNameColumn: firstNameColumn,
    lastNameColumn: lastNameColumn,
    genderColumn: genderColumn,
    ipAddressColumn: ipAddressColumn,
    hasHeaderRow: hasHeaderRow,
    allowPhase2: allowPhase2,
    removeDuplicate: removeDuplicate
) { result in
    switch result {
    case .Success(let response):
        NSLog("sendFile success response=\(response)")
    case .Failure(let error):
        NSLog("sendFile failure error=\(String(describing: error))")
    }
}
```

Bulk validation uses `https://bulkapi.zerobounce.net/v2`. See [v2 send file](https://www.zerobounce.net/docs/email-validation-api-quickstart/v2-send-file), [v2 file status](https://www.zerobounce.net/docs/email-validation-api-quickstart/v2-file-status), and [v2 get file](https://www.zerobounce.net/docs/email-validation-api-quickstart/v2-get-file). `ZBFileStatusResponse` includes `filePhase2Status` when the API returns it.

* ##### The getfile API allows users to get the validation results file for the file been submitted using sendfile API
```swift
let fileId = "<FILE_ID>";    // The returned file ID when calling sendfile API

ZeroBounceSDK.shared.getFile(fileId: fileId) { result in
    switch result {
    case .Success(let response):
        NSLog("getFile success response=\(response)")
    case .Failure(let error):
        NSLog("getFile failure error=\(String(describing: error))")
    }
}
```

Optional `download_type` and `activity_data` (validation only). An unknown or deleted file id, or a file still being processed, comes back as JSON (often on an HTTP 200) rather than a file. Any JSON body is returned as `.Failure(ZBError.httpError(message:statusCode:))` with the HTTP status, and no file is saved. `getFile` and `scoringGetFile` save the result in `Documents/SavedFiles` under a name that contains the file id, so two jobs never share a path, and only the last path component of a name the server suggests is kept. The SDK does not print the saved name. `emailFinderGetFile`, `domainSearchGetFile`, `getFileStreaming` and `scoringGetFileStreaming` take a `downloadPath` instead, and refuse an empty one, one that ends in a path separator and one that is an existing directory before sending; a symlink there is written through, and an existing file keeps its permissions. `getFile` with options:

```swift
let fileId = "<FILE_ID>";    // The returned file ID when calling sendfile API

ZeroBounceSDK.shared.getFile(
    fileId: fileId,
    options: ZBGetFileOptions(downloadType: .combined, activityData: true)
) { result in
    switch result {
    case .Success(let response):
        NSLog("getFile success response=\(response)")
    case .Failure(let error):
        NSLog("getFile failure error=\(String(describing: error))")
    }
}
```

* ##### Check the status of a file uploaded via "sendFile" method
```swift
let fileId = "<FILE_ID>";    // The returned file ID when calling sendfile API

ZeroBounceSDK.shared.fileStatus(fileId: fileId) { result in
    switch result {
    case .Success(let response):
        NSLog("fileStatus success response=\(response)")
    case .Failure(let error):
        NSLog("fileStatus failure error=\(String(describing: error))")
    }
}
```

A file status answer needs at least one non-null known field (`file_status`, `file_id`, `file_name`, `upload_date`, `file_phase_2_status`, `complete_percentage`, `error_reason`, `return_url` or a real `success` flag). An object with none of them (`{"foo":1}`, `{"":""}`) is `.Failure(ZBError.httpError(message:statusCode:))` with status 200, while `{"file_status":"Processing"}` and `{"success":true}` are results. The same holds for `scoringFileStatus` and the email finder and domain search file status calls. A `success` that is present but is not a flag (`5`, `"maybe"`, `[]`) fails with the same error.

* ##### Deletes the file that was submitted using sendfile API. File can be deleted only when its status is _`Complete`_
```swift
let fileId = "<FILE_ID>";    // The returned file ID when calling sendfile API

ZeroBounceSDK.shared.deleteFile(fileId: fileId) { result in
    switch result {
    case .Success(let response):
        NSLog("deleteFile success response=\(response)")
    case .Failure(let error):
        NSLog("deleteFile failure error=\(String(describing: error))")
    }
}
```

### AI Scoring API
* ##### The scoringSendFile API allows user to send a file for bulk email validation
```swift
let filePath = "<FILE_PATH>";       // Path to the local csv or txt file
let emailAddressColumn = 3;         // The index of "email" column in the file. Index starts at 1
let hasHeaderRow = true;            // If this is `true` the first row is considered as table headers
let returnUrl = "https://domain.com/called/after/processing/request";
// Optional; when nil it is not sent and the API removes duplicates. If more than 50% of the rows are
// duplicates and this is true, the API answers HTTP 400 instead of accepting the file.
let removeDuplicate: Bool? = false

// `allowPhase2` is not used for scoring sendfile (validation bulk only).

ZeroBounceSDK.shared.scoringSendFile(
    filePath: filePath,
    emailAddressColumn: emailAddressColumn,
    returnUrl: returnUrl,
    hasHeaderRow: hasHeaderRow,
    removeDuplicate: removeDuplicate
) { result in
    switch result {
    case .Success(let response):
        NSLog("sendFile success response=\(response)")
    case .Failure(let error):
        NSLog("sendFile failure error=\(String(describing: error))")
    }
}
```

* ##### The scoringGetFile API allows users to get the validation results file for the file been submitted using scoringSendFile API
```swift
let fileId = "<FILE_ID>";    // The returned file ID when calling scoringSendFile API

ZeroBounceSDK.shared.scoringGetFile(fileId: fileId) { result in
    switch result {
    case .Success(let response):
        NSLog("scoringGetFile success response=\(response)")
    case .Failure(let error):
        NSLog("scoringGetFile failure error=\(String(describing: error))")
    }
}
```

```swift
let fileId = "<FILE_ID>";    // The returned file ID when calling scoringSendFile API

ZeroBounceSDK.shared.scoringGetFile(
    fileId: fileId,
    options: ZBGetFileOptions(downloadType: .phase2, activityData: true) // activityData ignored for scoring
) { result in
    switch result {
    case .Success(let response):
        NSLog("scoringGetFile success response=\(response)")
    case .Failure(let error):
        NSLog("scoringGetFile failure error=\(String(describing: error))")
    }
}
```

* ##### Check the status of a file uploaded via "scoringSendFile" method
```swift
let fileId = "<FILE_ID>";    // The returned file ID when calling scoringSendFile API

ZeroBounceSDK.shared.scoringFileStatus(fileId: fileId) { result in
    switch result {
    case .Success(let response):
        NSLog("fileStatus success response=\(response)")
    case .Failure(let error):
        NSLog("fileStatus failure error=\(String(describing: error))")
    }
}
```

* ##### Deletes the file that was submitted using scoringSendFile API. File can be deleted only when its status is _`Complete`_
```swift
let fileId = "<FILE_ID>";    // The returned file ID when calling scoringSendFile API

ZeroBounceSDK.shared.scoringDeleteFile(fileId: fileId) { result in
    switch result {
    case .Success(let response):
        NSLog("deleteFile success response=\(response)")
    case .Failure(let error):
        NSLog("deleteFile failure error=\(String(describing: error))")
    }
}
```

## Validate options

`validate` takes a `ZBValidateOptions`. An option left `nil` is not sent, and
booleans go on the wire as the strings `"true"`/`"false"`.

```swift
ZeroBounceSDK.shared.validate(
    email: "<EMAIL>",
    options: ZBValidateOptions(
        timeout: 30,                 // 3-60 seconds
        activityData: true,          // fills activeInDays / activeFirstSeen
        verifyPlus: true,
        domainInfo: true,            // fills domainWebsiteExists / domainRegistrantCompanyName
        awaitDomainInfo: true,       // wait for the domain data; needs domainInfo, can add up to ~30 s
        greylistProcessing: true,
        callbackUrl: "https://example.com/greylist",
        usePost: true                // form-encoded POST /v2/validate instead of GET
    )
) { result in
    if case .Success(let response) = result {
        // "true", "false", "unchecked" or "not_found"
        print(response.domainWebsiteExists ?? "")
        // nil unless domain_info was requested and the API sent it
        for service in response.domainDetectedServices?.services ?? [] {
            print(service.name, service.key, service.category)
        }
        for integration in response.domainDetectedServices?.integrations ?? [] {
            print(integration.name, integration.key, integration.category)
        }
    }
}
```

`awaitDomainInfo` only takes effect with `domainInfo: true` and makes the call
wait for the domain data, which can add up to about 30 seconds: keep the HTTP
timeout at 60 seconds or more (the SDK default is 120). It is sent on single
validate only, never on `validateBatch`. `domainRegistrantCompanyName` is the
company name, `"unchecked"` or `"not_found"`.

`callbackUrl` is where the greylist retry posts its result, so it is rejected
without `greylistProcessing: true` — before any request is sent. While that
retry is still running the API answers with a `Message` and **no** `status` or
`processed_at`, so `ZBValidateResponse.status` and `.processedAt` are optional
and the text lands on `.message`.

## S3 and SFTP/FTP bulk

Queue a job on a file that already sits in your Amazon S3 bucket, or on your
SFTP/FTP server. See the [S3](https://www.zerobounce.net/docs/api-integrations/amazon-s3-bulk-api)
and [SFTP](https://www.zerobounce.net/docs/api-integrations/sftp_bulk_api) docs.
These live on the bulkapi host *without* the `/v2` path.

```swift
let zb = ZeroBounceSDK.shared

// Amazon S3. fileName is the full path, as returned by listS3files.
// Every one of these jobs needs both fileName and returnUrl: the docs call
// validateSFTPFile's fileName optional, but the live API answers
// "Empty parameter: file_name" without it.
let done = "https://example.com/zerobounce-done"
zb.emailFinderS3File(
    options: ZBBulkFileJobOptions(fileName: "lists/leads.csv", returnUrl: done)
) { _ in }
zb.domainSearchS3File(
    options: ZBBulkFileJobOptions(
        fileName: "lists/leads.csv",
        removeDuplicates: true,
        returnUrl: done
    )
) { _ in }

// SFTP/FTP. The server, path and protocol come from your ZeroBounce settings.
let sftp = ZBBulkFileJobOptions(fileName: "my_file.txt", returnUrl: done)
zb.validateSFTPFile(options: sftp) { _ in }
zb.scoreSFTPFile(options: sftp) { _ in }
zb.emailFinderSFTPFile(options: sftp) { _ in }
zb.domainSearchSFTPFile(options: sftp) { _ in }

// Note the field: this one takes export_path, not export_bucket.
// nil uses the export path from your settings.
zb.exportSFTPFile(fileId: "<FILE_ID>", exportPath: "/exports") { _ in }

// Validation and AI scoring of an S3 file. Both need a returnUrl: the docs
// call it optional, but POST /validateS3file without one answers HTTP 400
// "Provided return URL is not permitted: None".
zb.listS3files(bucket: "<BUCKET>", search: "leads") { _ in }

var validate = ZBValidateS3FileOptions(fileName: "lists/leads.csv", returnUrl: done)
validate.emailAddressColumn = 1
validate.hasHeaderRow = true
zb.validateS3File(options: validate) { _ in }

var score = ZBScoreS3FileOptions(fileName: "lists/leads.csv", returnUrl: done)
score.emailAddressColumn = 1
zb.scoreS3File(options: score) { _ in }

// export_bucket is optional: nil uses the export bucket from your settings.
zb.exportS3File(fileId: "<FILE_ID>", exportBucket: "my-bucket") { _ in }
zb.exportS3File(fileId: "<FILE_ID>", exportBucket: nil) { _ in }
```

The bulk email finder needs a name column as well as the domain column:
`first_name_column` or `full_name_column`, one of the two.

```swift
var finder = ZBEmailFinderSendFileOptions()
finder.firstNameColumn = 2   // or finder.fullNameColumn = 2
finder.lastNameColumn = 3
ZeroBounceSDK.shared.sendEmailFinderFile(
    filePath: "<FILE_PATH>",
    domainColumn: 1,
    options: finder
) { _ in }
```

## Inbox Placement Tester

Has its own base URL (on `bulkapi.zerobounce.net`) and sends camelCase JSON bodies. It authenticates with an
`Authorization: Bearer` header rather than the `api_key` parameter the rest of
the API takes, and it spends the account's inbox-test credits.

```swift
let zb = ZeroBounceSDK.shared

zb.getInboxPlacementProviders { _ in }
zb.getInboxPlacementTestTypes { _ in }

// name is at most 64 characters, testType is 1, 2 or 3, and test type 1 —
// the one you send the email for yourself — needs a senderEmail.
// providers caps how many seeds of a given provider the test uses;
// providerIds asks for a provider without capping it.
zb.createInboxPlacementTest(
    name: "Launch",
    options: ZBCreateInboxPlacementTestOptions(
        testType: 1,
        senderEmail: "news@example.com",
        providers: [ZBInboxPlacementTestProvider(id: 1, maxSeeds: 5)],
        webhookUrl: "https://example.com/ipt-webhook"
    )
) { _ in }

// Send your campaign to the seeds you got back, then read the results.
zb.getInboxPlacementTest(testId: "<TEST_ID>") { _ in }

// status is running or finished, pageSize is 1-100 and goes on the wire as
// page_size, which is the spelling the endpoint actually paginates by.
zb.listInboxPlacementTests(
    options: ZBListInboxPlacementTestsOptions(
        status: "finished",
        createdAfter: "2026-01-01",
        createdBefore: "2026-02-01",
        page: 1,
        pageSize: 25
    )
) { _ in }
zb.setInboxPlacementWebhook(webhookUrl: "https://example.com/ipt-webhook") { _ in }
zb.getInboxPlacementWebhook { _ in }
// An empty 2xx answer to the delete is a success, with an empty dictionary.
zb.deleteInboxPlacementTest(testId: "<TEST_ID>") { _ in }
```

## List evaluator

Upload a list for evaluation, read the result, and hand a finished evaluation
back for bulk validation. The evaluator has its own base URL, and the file id
is one path segment, so a slash in it stays encoded.

```swift
let zb = ZeroBounceSDK.shared

zb.sendListEvaluatorFile(filePath: "emails.csv", emailAddressColumn: 1) { _ in }
zb.getListEvaluatorResult(fileId: "<FILE_ID>") { _ in }

// The id of a finished evaluation, not a path: the live endpoint takes it as
// a form field.
zb.sendEvaluatedFile(fileId: "<FILE_ID>") { _ in }
```

## Warmup API

The [Warmup API](https://www.zerobounce.net/docs/warmup-api) is a separate
product: its own host, its own team-scoped key, and an `API-Key` header instead
of an `api_key` parameter. Use `ZeroBounceWarmup` with a Warmup API key;
`ZeroBounceSDK` stays for the validation key.

`ZeroBounceWarmup.baseUrl` is `https://warmup-api.zerobounce.net`; trailing slashes are
dropped when it is set. It follows the same rules as `ZeroBounceSDK`'s base
URLs: a refused `baseUrl` makes every call fail before anything is sent, with
the same text, and the error does not quote the URL.

The body comes back parsed — a dictionary, an array or a number depending on
the endpoint, and `nil` for the documented empty successes (HTTP 204 and an
empty 200). The two download endpoints hand over CSV text.

```swift
let warmup = ZeroBounceWarmup.shared
warmup.initialize(apiKey: "<YOUR_WARMUP_API_KEY>")

warmup.listSendingAccounts { _ in }
warmup.getEngagementRules { _ in }
warmup.getProgressToday { _ in }

// Add a from-address you run yourself. A standard rule is 0 to 4.
warmup.addSendingAccount(
    fromAddress: "sender@example.com",
    onboardingModel: ZeroBounceWarmup.selfManaged,
    options: ZBWarmupAddSendingAccountOptions(engagementRuleId: 0, ignoreConflict: true)
) { _ in }

// Or let ZeroBounce run it. timezoneOffsetHours is -11.0 to 14.0 and may be
// fractional (5.5); it replaces the whole-hour `timezoneOffset`, now deprecated.
warmup.addSendingAccount(
    fromAddress: "sender@example.com",
    onboardingModel: ZeroBounceWarmup.zbManaged,
    options: ZBWarmupAddSendingAccountOptions(
        emailContent: ZBWarmupEmailContent(
            companyName: "Example", companyWebsite: "https://example.com",
            companyDescription: "What the company does", typesOfEmails: ["newsletter"],
            exampleEmail: "A typical message"
        ),
        managedSending: ZBWarmupManagedSending(
            weekdaysOnly: true, timezone: "Asia/Kolkata", timezoneOffsetHours: 5.5,
            warmupStartDate: "2026-12-01"
        )
    )
) { _ in }

// A custom rule: replyPct 5-45, importantPct 5-40, clickPct 0-70 and at most
// importantPct x 1.75. All of it is checked before anything is sent.
warmup.createCustomEngagement(
    cFrom: "sender@example.com", replyPct: 10, importantPct: 20, clickPct: 30
) { _ in }

warmup.downloadSeeds { result in
    if case .Success(let csv) = result { print(csv) }
}

// Pass an email address, not a bare domain: that is what the live API wants.
warmup.checkDomainDmarc(fromAddress: "sender@example.com") { _ in }
```

`testSmtpConfiguration` stores nothing and sends its test message to a
ZeroBounce test recipient, not to `fromAddress`. The live API answers a failed
SMTP login with HTTP 500, which arrives as `ZBError.httpError` with
`statusCode` 500; the password never appears in that message.

## Per-API base URLs

The list evaluator and the Inbox Placement Tester have their own base URLs, not
paths built from the bulk one (both default to `bulkapi.zerobounce.net`), so
`initialize` alone leaves them pointing at the live API.

Every base URL must be `https://`, and trailing slashes are dropped when it is
set. A base URL with user information (`@`), a query or fragment (`?`, `#`), a
backslash, whitespace, a control or invisible character, invalid UTF-8, a
non-ASCII character or `%` in the host, or an encoded slash or dot segment in
the path is refused: every call built on it fails before anything is sent, and
the error does not quote the URL.

```swift
ZeroBounceSDK.shared.setListEvaluatorBaseUrl("https://bulkapi.zerobounce.net/v2/listevaluator")
ZeroBounceSDK.shared.setInboxPlacementBaseUrl("https://bulkapi.zerobounce.net/api/ipt")
```

## Testing code that uses the SDK

`ZeroBounceSDK` conforms to `ZeroBounceSDKProtocol` and `ZeroBounceWarmup` to
`ZeroBounceWarmupProtocol`. Each protocol has every public API method of its
class with the same signature; setup (`initialize`, the base URL setters,
`shared`, `setSessionConfiguration`) is left out. Have your code hold the
protocol and pass a fake in tests:

```swift
final class SignupGate {
    let client: any ZeroBounceSDKProtocol
    init(client: any ZeroBounceSDKProtocol = ZeroBounceSDK.shared) { self.client = client }

    func check(_ email: String, done: @escaping (Bool) -> Void) {
        client.validate(email: email) { result in
            if case .Success(let response) = result { done(response.status == .valid) } else { done(false) }
        }
    }
}

// In the test target: implement every requirement; the ones your code
// never calls can fail or call fatalError().
final class FakeZeroBounce: ZeroBounceSDKProtocol {
    var validateResult: ZeroBounceSDK.ZBResult<ZBValidateResponse> = .Failure(URLError(.notConnectedToInternet))
    func validate(email: String, ipAddress: String?,
                  completion: @escaping (ZeroBounceSDK.ZBResult<ZBValidateResponse>) -> ()) {
        completion(validateResult)
    }
    // ... the other requirements
}
```

A protocol cannot declare default arguments, so a requirement takes every
argument. A protocol extension adds, for each method with defaults, the
overload that leaves them all out (`validate(email:completion:)` above); to
pass only some of them, pass the rest explicitly (`nil` for an optional). Build
response values for a fake by decoding JSON, for example
`JSONDecoder().decode(ZBValidateResponse.self, from: data)`.

The protocols gain a requirement whenever the class gains a method, which
happens in minor releases, so a fake may need new methods after an upgrade.
Use them for fakes and type annotations; they are not a stable contract for
your own conforming types. To exercise the real client against canned HTTP
answers instead, see the next section.

## Stubbing HTTP in your tests

Requests go through the SDK's own `URLSession`, not `URLSession.shared`, so a
`URLProtocol` registered with `URLProtocol.registerClass(_:)` does not see
them. Hand the SDK a session configuration that carries your protocol instead.
It applies to `ZeroBounceSDK` and `ZeroBounceWarmup`; redirects are still
refused and only `https://` (or loopback) URLs are called.

```swift
final class StubProtocol: URLProtocol {
    override class func canInit(with request: URLRequest) -> Bool { true }
    override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }
    override func startLoading() {
        let response = HTTPURLResponse(url: request.url!, statusCode: 200, httpVersion: nil, headerFields: nil)!
        client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
        client?.urlProtocol(self, didLoad: Data(#"{"Credits":"100"}"#.utf8))
        client?.urlProtocolDidFinishLoading(self)
    }
    override func stopLoading() {}
}

let configuration = URLSessionConfiguration.ephemeral
configuration.protocolClasses = [StubProtocol.self]
ZeroBounceSDK.setSessionConfiguration(configuration)   // e.g. in setUp()

// ... exercise your code ...

ZeroBounceSDK.setSessionConfiguration(nil)             // back to the default, e.g. in tearDown()
```

## Sample App
- You can also clone the repo and access the Sample App inside the project to check out some examples. Just initialize the SDK with your own API key and uncomment the endpoint that you want to test.

## Running Unit Tests

Unit tests are located in `Zero Bounce iOS SDKTests/Zero_Bounce_iOS_SDKTests.swift` (the secret-redaction tests are in `Zero Bounce iOS SDKTests/SecretRedactionTests.swift`) and use XCTest with the [Mocker](https://github.com/WeTransfer/Mocker) library for HTTP mocking.

### Option 1: Xcode (Recommended)

1. Open `Zero Bounce iOS SDK.xcworkspace` in Xcode
2. Select the **Zero Bounce iOS SDK** scheme
3. Press **⌘U** (or **Product → Test**)

### Option 2: Command Line (macOS)

**Prerequisites:** macOS with Xcode and CocoaPods installed.

```bash
cd zero-bounce-ios-sdk

# Install dependencies
pod install

# Run tests using Mac Catalyst (no iOS Simulator required)
xcodebuild test \
  -workspace "Zero Bounce iOS SDK.xcworkspace" \
  -scheme "Zero Bounce iOS SDK" \
  -destination 'platform=macOS,variant=Mac Catalyst' \
  -skip-testing:"Zero Bounce iOS SDKTests/LiveApiTests" \
  CODE_SIGN_IDENTITY="-" \
  CODE_SIGNING_REQUIRED=NO \
  CODE_SIGNING_ALLOWED=NO \
  ENABLE_USER_SCRIPT_SANDBOXING=NO
```

The command above skips the opt-in live suite, which calls the
real API. To run it, with keys from the environment only:

```bash
export ZEROBOUNCE_API_KEY=... ZEROBOUNCE_WARMUP_API_KEY=...
export ZEROBOUNCE_LIVE_SPEND=1 ZEROBOUNCE_LIVE_CHANGES=1
xcodebuild test \
  -workspace "Zero Bounce iOS SDK.xcworkspace" \
  -scheme "Zero Bounce iOS SDK" \
  -destination 'platform=macOS,variant=Mac Catalyst' \
  -only-testing:"Zero Bounce iOS SDKTests/LiveApiTests" \
  CODE_SIGN_IDENTITY="-" CODE_SIGNING_REQUIRED=NO \
  CODE_SIGNING_ALLOWED=NO ENABLE_USER_SCRIPT_SANDBOXING=NO
```

Without `ZEROBOUNCE_LIVE_SPEND` it makes only free calls, and without any key
it does nothing. `ZEROBOUNCE_LIVE_CHANGES=1` makes reversible account changes,
each undone in the same run.

`xcodebuild` does not pass its own environment to the test process, so export
each variable a second time with a `TEST_RUNNER_` prefix; the prefix is
stripped on the way in:

```bash
export TEST_RUNNER_ZEROBOUNCE_API_KEY="$ZEROBOUNCE_API_KEY"
export TEST_RUNNER_ZEROBOUNCE_WARMUP_API_KEY="$ZEROBOUNCE_WARMUP_API_KEY"
export TEST_RUNNER_ZEROBOUNCE_LIVE_SPEND=1 TEST_RUNNER_ZEROBOUNCE_LIVE_CHANGES=1
```

Pass them as environment variables rather than `xcodebuild` build settings: a
build setting is a command-line argument, and arguments are visible to anyone
who can run `ps`.


**With iOS Simulator** (requires a simulator runtime from Xcode → Settings → Components). Use a device id that exists on your Mac (`xcrun simctl list devices available`).

Put derived data **outside the repository**. With the default in-repo `build/` directory, copying the **Mocker** test framework into the simulator fails with a wall of `rsync: ... Operation not permitted` errors that look like a build break but are a sandbox problem:

```bash
xcodebuild build-for-testing \
  -workspace "Zero Bounce iOS SDK.xcworkspace" \
  -scheme "Zero Bounce iOS SDK" \
  -sdk iphonesimulator \
  -derivedDataPath /tmp/zb-ios-dd

xcodebuild test-without-building \
  -workspace "Zero Bounce iOS SDK.xcworkspace" \
  -scheme "Zero Bounce iOS SDK" \
  -destination "id=<SIMULATOR_UDID>" \
  -derivedDataPath /tmp/zb-ios-dd
```

If `xcodebuild` reports `CoreSimulator is out of date`, run `xcrun simctl list devices available` once — it reinstalls the matching service — then retry.

### Expected Output

All the offline unit tests should pass (the Mac Catalyst command above skips the live suite; the simulator command does not, so add `-skip-testing:"Zero Bounce iOS SDKTests/LiveApiTests"` to it):

```
** TEST SUCCEEDED **
   Executed N tests, with 0 failures (0 unexpected)
```

**Any of the following email addresses can be used for testing the API, no credits are charged for these test email addresses:**
* [disposable@example.com](mailto:disposable@example.com)
* [invalid@example.com](mailto:invalid@example.com)
* [valid@example.com](mailto:valid@example.com)
* [toxic@example.com](mailto:toxic@example.com)
* [donotmail@example.com](mailto:donotmail@example.com)
* [spamtrap@example.com](mailto:spamtrap@example.com)
* [abuse@example.com](mailto:abuse@example.com)
* [unknown@example.com](mailto:unknown@example.com)
* [catch_all@example.com](mailto:catch_all@example.com)
* [antispam_system@example.com](mailto:antispam_system@example.com)
* [does_not_accept_mail@example.com](mailto:does_not_accept_mail@example.com)
* [exception_occurred@example.com](mailto:exception_occurred@example.com)
* [failed_smtp_connection@example.com](mailto:failed_smtp_connection@example.com)
* [failed_syntax_check@example.com](mailto:failed_syntax_check@example.com)
* [forcible_disconnect@example.com](mailto:forcible_disconnect@example.com)
* [global_suppression@example.com](mailto:global_suppression@example.com)
* [greylisted@example.com](mailto:greylisted@example.com)
* [leading_period_removed@example.com](mailto:leading_period_removed@example.com)
* [mail_server_did_not_respond@example.com](mailto:mail_server_did_not_respond@example.com)
* [mail_server_temporary_error@example.com](mailto:mail_server_temporary_error@example.com)
* [mailbox_quota_exceeded@example.com](mailto:mailbox_quota_exceeded@example.com)
* [mailbox_not_found@example.com](mailto:mailbox_not_found@example.com)
* [no_dns_entries@example.com](mailto:no_dns_entries@example.com)
* [possible_trap@example.com](mailto:possible_trap@example.com)
* [possible_typo@example.com](mailto:possible_typo@example.com)
* [role_based@example.com](mailto:role_based@example.com)
* [timeout_exceeded@example.com](mailto:timeout_exceeded@example.com)
* [unroutable_ip_address@example.com](mailto:unroutable_ip_address@example.com)
* [free_email@example.com](mailto:free_email@example.com)

## Publish

1. Set the same version in `s.version` in `ZeroBounceSDK.podspec` and in every `MARKETING_VERSION` in `Zero Bounce iOS SDK.xcodeproj/project.pbxproj` (both build configurations), commit, tag (`vX.Y.Z`), push the tag. The workflow refuses a tag that differs from either.
2. **Actions → Publish → Run workflow** with that tag. It validates the tag, runs the tests and the Swift package build, pushes the pod to CocoaPods trunk and creates the GitHub release. Tick `skip_trunk` to create the release without the trunk push; if the trunk push fails, the release is still created.

Registry: [ZeroBounceSDK on CocoaPods](https://cocoapods.org/pods/ZeroBounceSDK)

## License

MIT. See [LICENSE](LICENSE).
