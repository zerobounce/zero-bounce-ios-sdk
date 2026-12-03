//
//  Zero_Bounce_iOS_SDKTests.swift
//  Zero Bounce iOS SDKTests
//
//  Created by ZeroBounce on 08/07/2019.
//  Copyright © 2019 ZeroBounce. All rights reserved.
//

import XCTest
import Mocker
@testable import Zero_Bounce_iOS_SDK

class Zero_Bounce_iOS_SDKTests: XCTestCase {
    private let apiKey = "test-api-key"
    private var liveSession: URLSession!

    override func setUp() {
        ZeroBounceSDK.shared.initialize(apiKey: apiKey)
        // The SDK no longer uses URLSession.shared, because a shared session
        // cannot refuse a redirect, and URLProtocol.registerClass reaches only
        // that one. Mocker's protocol goes on the SDK's session instead.
        liveSession = ZeroBounceSDK.urlSession
        ZeroBounceSDK.urlSession = ZeroBounceSDK.makeSession(protocolClasses: [MockingURLProtocol.self])
    }

    override func tearDown() {
        ZeroBounceSDK.urlSession = liveSession
        Mocker.removeAll()
    }

    // MARK: Get Credits
    func testGetCredits() {
        let apiEndpoint = URL(
            string: "\(ZeroBounceSDK.shared.apiBaseUrl)/getcredits?api_key=\(ZeroBounceSDK.shared.apiKey!)"
        )!
        let credits = "3000"
        let creditsResponse = ZBCreditsResponse(credits: credits)
        let mockedData = try! JSONEncoder().encode(creditsResponse)
        let mock = Mock(url: apiEndpoint, dataType: .json, statusCode: 200, data: [.get: mockedData])
        mock.register()

        let requestExpectation = expectation(description: "Request should finish")
        ZeroBounceSDK.shared.getCredits() { result in
            defer { requestExpectation.fulfill() }
            switch result {
            case .Success(let response):
                NSLog("getCredits success response=\(response)")
                XCTAssertEqual(response.credits, credits)
                
            case .Failure(let error):
                NSLog("getCredits failure error=\(String(describing: error))")
                XCTAssertTrue(false)
            }
        }

        wait(for: [requestExpectation], timeout: 60)
    }
    
    func testGetCreditsStatusError() {
        let apiEndpoint = URL(
            string: "\(ZeroBounceSDK.shared.apiBaseUrl)/getcredits?api_key=\(ZeroBounceSDK.shared.apiKey!)"
        )!
        let credits = "3000"
        let creditsResponse = ZBCreditsResponse(credits: credits)
        let mockedData = try! JSONEncoder().encode(creditsResponse)
        let mock = Mock(url: apiEndpoint, dataType: .json, statusCode: 400, data: [.get: mockedData])
        mock.register()

        let requestExpectation = expectation(description: "Request should finish")
        ZeroBounceSDK.shared.getCredits() { result in
            defer { requestExpectation.fulfill() }
            switch result {
            case .Success(let response):
                NSLog("getCredits success response=\(response)")
                XCTAssertTrue(false)
                
            case .Failure(let error):
                NSLog("getCredits failure error=\(String(describing: error))")
                let text = (error as? LocalizedError)?.errorDescription ?? ""
                XCTAssertLessThan(text.count, 500)
                XCTAssertNil(text.range(of: "<html"))
            }
        }

        wait(for: [requestExpectation], timeout: 60)
    }
    
    // MARK: Get API Usage
    func testGetApiUsage() {
        let startDate = Calendar.current.date(byAdding: .day, value: -10, to: Date())!
        let endDate = Date()
        let startString = ZeroBounceSDK.shared.dateFormatter.string(from: startDate)
        let endString = ZeroBounceSDK.shared.dateFormatter.string(from: endDate)
        
        let apiEndpoint = URL(
            string: "\(ZeroBounceSDK.shared.apiBaseUrl)/getapiusage?api_key=\(ZeroBounceSDK.shared.apiKey!)&start_date=\(startString)&end_date=\(endString)"
        )!
        
        let apiUsageResponse = ZBGetApiUsageResponse(
            total: 1, statusValid: 1, statusInvalid: 0, statusCatchAll: 0,
            statusDoNotMail: 0, statusSpamtrap: 0, statusUnknown: 0, subStatusToxic: 0,
            subStatusDisposable: 0, subStatusRoleBased: 0,
            subStatusPossibleTrap: 0, subStatusGlobalSuppression: 0,
            subStatusTimeoutExceeded: 0, subStatusMailServerTemporaryError: 0,
            subStatusMailServerDidNotResponse: 0, subStatusGreyListed: 0,
            subStatusAntiSpamSystem: 0, subStatusDoesNotAcceptMail: 0,
            subStatusExceptionOccurred: 0, subStatusFailedSyntaxCheck: 0,
            subStatusMailboxNotFound: 0, subStatusUnRoutableIpAddress: 0,
            subStatusPossibleTypo: 0, subStatusNoDnsEntries: 0,
            subStatusRoleBasedCatchAll: 0, subStatusMailboxQuotaExceeded: 0,
            subStatusForcibleDisconnect: 0, subStatusFailedSmtpConnection: 0,
            subStatusAcceptAll: 0, subStatusMxForward: 0, subStatusAlternate: 0,
            subStatusAllowed: 0, subStatusBlocked: 0, subStatusGold: 0,
            subStatusRoleBasedAcceptAll: 0, startDate: startString, endDate: endString
        )
        
        let mockedData = try! JSONEncoder().encode(apiUsageResponse)
        let mock = Mock(url: apiEndpoint, dataType: .json, statusCode: 200, data: [.get: mockedData])
        mock.register()

        let requestExpectation = expectation(description: "Request should finish")
        ZeroBounceSDK.shared.getApiUsage(startDate: startDate, endDate: endDate) { result in
            defer { requestExpectation.fulfill() }
            switch result {
            case .Success(let response):
                NSLog("getApiUsage success response=\(response)")
                XCTAssertEqual(response, apiUsageResponse)
                
            case .Failure(let error):
                NSLog("getApiUsage failure error=\(String(describing: error))")
                XCTAssertTrue(false)
            }
        }

        wait(for: [requestExpectation], timeout: 60)
    }
    
    // MARK: Get Activity Data
    func testGetActivityData() {
        let email = "example@gmail.com"
        let apiEndpoint = URL(
            string: "\(ZeroBounceSDK.shared.apiBaseUrl)/activity?api_key=\(ZeroBounceSDK.shared.apiKey!)&email=\(email)"
        )!
        let activityResponse = ZBActivityDataResponse(found: true, activeInDays: "20")
        
        let mockedData = try! JSONEncoder().encode(activityResponse)
        let mock = Mock(url: apiEndpoint, dataType: .json, statusCode: 200, data: [.get: mockedData])
        mock.register()

        let requestExpectation = expectation(description: "Request should finish")
        ZeroBounceSDK.shared.getActivityData(email: email) { result in
            defer { requestExpectation.fulfill() }
            switch result {
            case .Success(let response):
                NSLog("getActivityData success response=\(response)")
                XCTAssertEqual(response, activityResponse)
                
            case .Failure(let error):
                NSLog("getActivityData failure error=\(String(describing: error))")
                XCTAssertTrue(false)
            }
        }

        wait(for: [requestExpectation], timeout: 60)
    }

    // MARK: Priority 3
    func testSendEmailFinderFile() {
        let apiEndpoint = URL(string: "\(ZeroBounceSDK.shared.bulkApiRootUrl)/email-finder/sendfile")!
        let sendResponse = ZBSendFileResponse(success: true, message: "", fileName: "out.csv", fileId: "f1")
        let mockedData = try! JSONEncoder().encode(sendResponse)
        let mock = Mock(url: apiEndpoint, dataType: .json, statusCode: 200, data: [.post: mockedData])
        mock.register()

        let csvPath = NSTemporaryDirectory() + "finder-p3.csv"
        try! "domain,name\nacme.com,Jane\n".write(toFile: csvPath, atomically: true, encoding: .utf8)

        // The bulk email finder needs first_name_column or full_name_column.
        var options = ZBEmailFinderSendFileOptions()
        options.firstNameColumn = 2

        let requestExpectation = expectation(description: "Request should finish")
        ZeroBounceSDK.shared.sendEmailFinderFile(filePath: csvPath, domainColumn: 1, options: options) { result in
            defer { requestExpectation.fulfill() }
            switch result {
            case .Success(let response):
                XCTAssertEqual(response.fileId, "f1")
            case .Failure:
                XCTFail("sendEmailFinderFile should succeed")
            }
        }
        wait(for: [requestExpectation], timeout: 60)
    }

    func testValidateS3File() {
        let apiEndpoint = URL(string: "\(ZeroBounceSDK.shared.bulkApiRootUrl)/validateS3file")!
        let sendResponse = ZBSendFileResponse(success: true, message: "", fileName: "", fileId: "s3-1")
        let mockedData = try! JSONEncoder().encode(sendResponse)
        let mock = Mock(url: apiEndpoint, dataType: .json, statusCode: 200, data: [.post: mockedData])
        mock.register()

        let requestExpectation = expectation(description: "Request should finish")
        let options = ZBValidateS3FileOptions(
            fileName: "bucket/key.csv",
            returnUrl: "https://example.com/done"
        )
        ZeroBounceSDK.shared.validateS3File(options: options) { result in
            defer { requestExpectation.fulfill() }
            switch result {
            case .Success(let response):
                XCTAssertEqual(response.fileId, "s3-1")
            case .Failure:
                XCTFail("validateS3File should succeed")
            }
        }
        wait(for: [requestExpectation], timeout: 60)
    }

    func testListS3files() {
        let apiEndpoint = URL(string: "\(ZeroBounceSDK.shared.bulkApiRootUrl)/listS3files")!
        let payload = """
        [{"name":"uploads/list.csv","size":100,"last_modified":"2024-01-01T00:00:00Z"}]
        """.data(using: .utf8)!
        let mock = Mock(url: apiEndpoint, ignoreQuery: true, dataType: .json, statusCode: 200, data: [.get: payload])
        mock.register()

        let requestExpectation = expectation(description: "Request should finish")
        ZeroBounceSDK.shared.listS3files(bucket: "my-bucket", search: "list") { result in
            defer { requestExpectation.fulfill() }
            switch result {
            case .Success(let entries):
                XCTAssertEqual(entries.count, 1)
                XCTAssertEqual(entries[0].name, "uploads/list.csv")
                XCTAssertEqual(entries[0].size, 100)
            case .Failure:
                XCTFail("listS3files should succeed")
            }
        }
        wait(for: [requestExpectation], timeout: 60)
    }

    func testAddFilter() {
        let apiEndpoint = URL(string: "\(ZeroBounceSDK.shared.apiBaseUrl)/filters/add")!
        let mockedData = "{\"success\":true}".data(using: .utf8)!
        let mock = Mock(url: apiEndpoint, dataType: .json, statusCode: 200, data: [.post: mockedData])
        mock.register()

        let requestExpectation = expectation(description: "Request should finish")
        ZeroBounceSDK.shared.addFilter(rule: "allow", target: "email", value: "user@example.com") { result in
            defer { requestExpectation.fulfill() }
            switch result {
            case .Success(let dict):
                XCTAssertEqual(dict["success"] as? Bool, true)
            case .Failure:
                XCTFail("addFilter should succeed")
            }
        }
        wait(for: [requestExpectation], timeout: 60)
    }

    // MARK: Score Email
    func testScoreEmail() {
        let email = "mark@gmail.com"
        let apiEndpoint = URL(
            string: "\(ZeroBounceSDK.shared.apiBaseUrl)/scoring?api_key=\(ZeroBounceSDK.shared.apiKey!)&email=\(email)"
        )!
        let scoreResponse = ZBScoreEmailResponse(email: email, score: 10)

        let mockedData = try! JSONEncoder().encode(scoreResponse)
        let mock = Mock(url: apiEndpoint, dataType: .json, statusCode: 200, data: [.get: mockedData])
        mock.register()

        let requestExpectation = expectation(description: "Request should finish")
        ZeroBounceSDK.shared.scoreEmail(email: email) { result in
            defer { requestExpectation.fulfill() }
            switch result {
            case .Success(let response):
                XCTAssertEqual(response, scoreResponse)
            case .Failure:
                XCTFail("scoreEmail should succeed")
            }
        }

        wait(for: [requestExpectation], timeout: 60)
    }

    func testScoreEmailPost() {
        let email = "mark@gmail.com"
        let apiEndpoint = URL(string: "\(ZeroBounceSDK.shared.apiBaseUrl)/scoring")!
        let scoreResponse = ZBScoreEmailResponse(email: email, score: 10)

        let mockedData = try! JSONEncoder().encode(scoreResponse)
        let mock = Mock(url: apiEndpoint, dataType: .json, statusCode: 200, data: [.post: mockedData])
        mock.register()

        let requestExpectation = expectation(description: "Request should finish")
        ZeroBounceSDK.shared.scoreEmailPost(email: email) { result in
            defer { requestExpectation.fulfill() }
            switch result {
            case .Success(let response):
                XCTAssertEqual(response, scoreResponse)
            case .Failure:
                XCTFail("scoreEmailPost should succeed")
            }
        }

        wait(for: [requestExpectation], timeout: 60)
    }
    
    // MARK: Validate
    // MARK: - sub_status decoding (RD-66)

    private func decodeValidateResponse(status: String, subStatus: String) throws -> ZBValidateResponse {
        let json = """
        {"address":"agent@example.com","status":"\(status)","sub_status":"\(subStatus)"}
        """.data(using: .utf8)!
        return try JSONDecoder().decode(ZBValidateResponse.self, from: json)
    }

    func testSubStatusAiAgentMailboxWithValidStatus() throws {
        let response = try decodeValidateResponse(status: "valid", subStatus: "ai_agent_mailbox")
        XCTAssertEqual(response.status, .valid)
        XCTAssertEqual(response.subStatus, .aiAgentMailbox)
    }

    func testSubStatusAiAgentMailboxWithCatchAllStatus() throws {
        let response = try decodeValidateResponse(status: "catch-all", subStatus: "ai_agent_mailbox")
        XCTAssertEqual(response.status, .catchAll)
        XCTAssertEqual(response.subStatus, .aiAgentMailbox)
    }

    func testUnknownSubStatusDecodesToUnknownInsteadOfThrowing() throws {
        // Before RD-66 this threw DecodingError.dataCorrupted and failed the
        // entire validate response, because synthesised Codable rejects an
        // unrecognised raw value and Optional only covers a missing/null key.
        let response = try decodeValidateResponse(status: "valid", subStatus: "some_future_sub_status")
        XCTAssertEqual(response.status, .valid)
        XCTAssertEqual(response.subStatus, .unknown)
    }

    func testValidate() {
        let email = "example@gmail.com"
        let ipAddress = "1.1.1.1"
        let apiEndpoint = URL(
            string: "\(ZeroBounceSDK.shared.apiBaseUrl)/validate?api_key=\(ZeroBounceSDK.shared.apiKey!)&email=\(email)&ip_address=\(ipAddress)"
        )!
        let validateResponse = ZBValidateResponse(
            address: email, status: .valid, subStatus: nil, account: "",
            domain: "", didYouMean: "", domainAgeDays: "",
            activeInDays: "30", activeFirstSeen: "2024-01-15",
            freeEmail: true, mxFound: true, mxRecord: "",
            smtpProvider: "", catchallDomain: false,
            firstName: nil, lastName: nil, gender: nil,
            city: nil, region: nil, zipCode: nil, country: nil, processedAt: "date",
            domainWebsiteExists: nil, domainRegistrantCompanyName: nil, message: nil
        )
        
        let mockedData = try! JSONEncoder().encode(validateResponse)
        let mock = Mock(url: apiEndpoint, dataType: .json, statusCode: 200, data: [.get: mockedData])
        mock.register()

        let requestExpectation = expectation(description: "Request should finish")
        ZeroBounceSDK.shared.validate(email: email, ipAddress: ipAddress) { result in
            defer { requestExpectation.fulfill() }
            switch result {
            case .Success(let response):
                NSLog("validate success response=\(response)")
                XCTAssertEqual(response, validateResponse)
                
            case .Failure(let error):
                NSLog("validate failure error=\(String(describing: error))")
                XCTAssertTrue(false)
            }
        }

        wait(for: [requestExpectation], timeout: 60)
    }
    
    func testValidateWithError() {
        let email = "example@gmail.com"
        let ipAddress = "1.1.1.1"
        let apiEndpoint = URL(
            string: "\(ZeroBounceSDK.shared.apiBaseUrl)/validate?api_key=\(ZeroBounceSDK.shared.apiKey!)&email=\(email)&ip_address=\(ipAddress)"
        )!
        let validateResponse = ["error": "Error test"]
        
        let mockedData = try! JSONEncoder().encode(validateResponse)
        let mock = Mock(url: apiEndpoint, dataType: .json, statusCode: 200, data: [.get: mockedData])
        mock.register()

        let requestExpectation = expectation(description: "Request should finish")
        ZeroBounceSDK.shared.validate(email: email, ipAddress: ipAddress) { result in
            defer { requestExpectation.fulfill() }
            switch result {
            case .Success(let response):
                NSLog("validate success response=\(response)")
                XCTAssertTrue(false)
                
            case .Failure(let error):
                NSLog("validate failure error=\(String(describing: error))")
                switch error as? ZBError {
                case .httpError(let message, let statusCode):
                    XCTAssertEqual(message, "Error test")
                    XCTAssertEqual(statusCode, 200)

                default:
                    XCTAssertTrue(false)
                }
            }
        }

        wait(for: [requestExpectation], timeout: 60)
    }
    
    func testValidateWithMessage() {
        let email = "example@gmail.com"
        let ipAddress = "1.1.1.1"
        let apiEndpoint = URL(
            string: "\(ZeroBounceSDK.shared.apiBaseUrl)/validate?api_key=\(ZeroBounceSDK.shared.apiKey!)&email=\(email)&ip_address=\(ipAddress)"
        )!
        let validateResponse = ["unexpected_message": "Message"]
        
        let mockedData = try! JSONEncoder().encode(validateResponse)
        let mock = Mock(url: apiEndpoint, dataType: .json, statusCode: 200, data: [.get: mockedData])
        mock.register()

        let requestExpectation = expectation(description: "Request should finish")
        ZeroBounceSDK.shared.validate(email: email, ipAddress: ipAddress) { result in
            defer { requestExpectation.fulfill() }
            switch result {
            case .Success(let response):
                NSLog("validate success response=\(response)")
                XCTAssertTrue(false)
                
            case .Failure(let error):
                NSLog("validate failure error=\(String(describing: error))")
                // JSON of another shape on a 200 is an API error with that
                // status, not a decode error.
                switch error as? ZBError {
                case .httpError(let message, let statusCode):
                    XCTAssertEqual(message, "Message")
                    XCTAssertEqual(statusCode, 200)
                    
                default:
                    XCTAssertTrue(false)
                }
            }
        }

        wait(for: [requestExpectation], timeout: 60)
    }
    
    // MARK: Validate Batch
    func testValidateBatch() {
        let emails = [["email_address": "example@gmail.com"], ["email_address": "example2@gmail.com", "ip_address": "1.1.1.1"]]
        let apiEndpoint = URL(string: "\(ZeroBounceSDK.shared.apiBaseUrl)/validatebatch")!
        let validateResponse = ZBValidateResponse(
            address: "example@gmail.com", status: .valid, subStatus: nil, account: "",
            domain: "", didYouMean: "", domainAgeDays: "",
            activeInDays: "30", activeFirstSeen: "2024-01-15",
            freeEmail: true, mxFound: true, mxRecord: "",
            smtpProvider: "", catchallDomain: false,
            firstName: nil, lastName: nil, gender: nil,
            city: nil, region: nil, zipCode: nil, country: nil, processedAt: "date",
            domainWebsiteExists: nil, domainRegistrantCompanyName: nil, message: nil
        )
        let validateBatchResponse = ZBValidateBatchResponse(emailBatch: [validateResponse], errors: [])
        
        let mockedData = try! JSONEncoder().encode(validateBatchResponse)
        let mock = Mock(url: apiEndpoint, dataType: .json, statusCode: 200, data: [.post: mockedData])
        mock.register()

        let requestExpectation = expectation(description: "Request should finish")
        ZeroBounceSDK.shared.validateBatch(emails: emails) { result in
            defer { requestExpectation.fulfill() }
            switch result {
            case .Success(let response):
                NSLog("validate success response=\(response)")
                XCTAssertEqual(response , validateBatchResponse)
                
            case .Failure(let error):
                NSLog("validate failure error=\(String(describing: error))")
                XCTAssertTrue(false)
            }
        }

        wait(for: [requestExpectation], timeout: 60)
    }
    
    func testValidateBatchDecodeError() {
        let emails = [["email_address": "example@gmail.com"], ["email_address": "example2@gmail.com", "ip_address": "1.1.1.1"]]
        let apiEndpoint = URL(string: "\(ZeroBounceSDK.shared.apiBaseUrl)/validatebatch")!
        
        let mock = Mock(url: apiEndpoint, dataType: .json, statusCode: 200, data: [.post: Data()])
        mock.register()

        let requestExpectation = expectation(description: "Request should finish")
        ZeroBounceSDK.shared.validateBatch(emails: emails) { result in
            defer { requestExpectation.fulfill() }
            switch result {
            case .Success(let response):
                NSLog("validate success response=\(response)")
                XCTAssertTrue(false)
                
            case .Failure(let error):
                NSLog("validate failure error=\(String(describing: error))")
                // An empty 200 body is an error, and the status is kept.
                switch error as? ZBError {
                case .httpError(_, let statusCode):
                    XCTAssertEqual(statusCode, 200)

                default:
                    XCTAssertTrue(false)
                }
            }
        }

        wait(for: [requestExpectation], timeout: 60)
    }
    
    func testValidateBatchNotInitializedError() {
        let emails = [["email_address": "example@gmail.com"], ["email_address": "example2@gmail.com", "ip_address": "1.1.1.1"]]
        ZeroBounceSDK.shared.apiKey = nil
        let apiEndpoint = URL(string: "\(ZeroBounceSDK.shared.apiBaseUrl)/validatebatch")!
        
        let validateBatchResponse = ZBValidateBatchResponse(emailBatch: [], errors: [])
        let mockedData = try! JSONEncoder().encode(validateBatchResponse)
        let mock = Mock(url: apiEndpoint, dataType: .json, statusCode: 200, data: [.post: mockedData])
        mock.register()

        let requestExpectation = expectation(description: "Request should finish")
        ZeroBounceSDK.shared.validateBatch(emails: emails) { result in
            defer { requestExpectation.fulfill() }
            switch result {
            case .Success(let response):
                NSLog("validate success response=\(response)")
                XCTAssertTrue(false)
                
            case .Failure(let error):
                NSLog("validate failure error=\(String(describing: error))")
                switch error as? ZBError {
                case .notInitialized:
                    XCTAssertTrue(true)
                    
                default:
                    XCTAssertTrue(false)
                }
            }
        }

        wait(for: [requestExpectation], timeout: 60)
    }
    
    // MARK: Email finder
    func testFindEmail() {
        let domain = "example.com"
        let firstName = "Example"
        
        let apiEndpointDomain = URL(
            string: "\(ZeroBounceSDK.shared.apiBaseUrl)/guessformat?api_key=\(apiKey)&domain=\(domain)&first_name=\(firstName)"
        )!
        let emailFinderDomainResponse = ZBEmailFinderResponse(
            email: "example@example.com", emailConfidence: .medium, domain: domain,
            companyName: "", didYouMean: "", failureReason: ""
        )
        
        let mockedDataDomain = try! JSONEncoder().encode(emailFinderDomainResponse)
        let mockDomain = Mock(url: apiEndpointDomain, dataType: .json, statusCode: 200, data: [.get: mockedDataDomain])
        mockDomain.register()

        let domainRequestExpectation = expectation(description: "Request should finish")
        ZeroBounceSDK.shared.findEmail(domain: domain, firstName: firstName) { result in
            defer { domainRequestExpectation.fulfill() }
            switch result {
            case .Success(let response):
                NSLog("guessFormat success response=\(response)")
                XCTAssertEqual(response, emailFinderDomainResponse)
                
            case .Failure(let error):
                NSLog("guessFormat failure error=\(String(describing: error))")
                XCTAssertTrue(false)
            }
        }

        wait(for: [domainRequestExpectation], timeout: 60)
    }
    
    /// first_name is optional on /guessformat, so a last name alone is a
    /// valid email finder search and parses the same response.
    func testFindEmailWithoutAFirstName() {
        let domain = "example.com"

        let apiEndpointDomain = URL(
            string: "\(ZeroBounceSDK.shared.apiBaseUrl)/guessformat?api_key=\(apiKey)&domain=\(domain)&last_name=Doe"
        )!
        let expected = ZBEmailFinderResponse(
            email: "jdoe@example.com", emailConfidence: .high, domain: domain,
            companyName: "", didYouMean: "", failureReason: ""
        )
        let mockedData = try! JSONEncoder().encode(expected)
        Mock(url: apiEndpointDomain, dataType: .json, statusCode: 200, data: [.get: mockedData]).register()

        let requestExpectation = expectation(description: "Request should finish")
        ZeroBounceSDK.shared.findEmail(domain: domain, lastName: "Doe") { result in
            defer { requestExpectation.fulfill() }
            switch result {
            case .Success(let response):
                XCTAssertEqual(response, expected)
            case .Failure(let error):
                XCTFail("findEmail without a first name should succeed: \(error)")
            }
        }

        wait(for: [requestExpectation], timeout: 60)
    }

    // MARK: Domain search
    func testFindDomain() {
        let domain = "example.com"
        
        let apiEndpointDomain = URL(
            string: "\(ZeroBounceSDK.shared.apiBaseUrl)/guessformat?api_key=\(apiKey)&domain=\(domain)"
        )!
        let domainSearchDomainResponse = ZBDomainSearchResponse(
            domain: domain, companyName: "", format: "first",
            confidence: .medium, didYouMean: "", failureReason: "",
            otherDomainFormats: [
                ZBDomainFormat(format: "first.last", confidence: .medium),
                ZBDomainFormat(format: "firstl", confidence: .low),
                ZBDomainFormat(format: "last_first", confidence: .unknown)
            ]
        )

        let mockedDataDomain = try! JSONEncoder().encode(domainSearchDomainResponse)
        let mockDomain = Mock(url: apiEndpointDomain, dataType: .json, statusCode: 200, data: [.get: mockedDataDomain])
        mockDomain.register()

        let domainRequestExpectation = expectation(description: "Request should finish")
        ZeroBounceSDK.shared.findDomain(domain: domain) { result in
            defer { domainRequestExpectation.fulfill() }
            switch result {
            case .Success(let response):
                NSLog("guessFormat success response=\(response)")
                XCTAssertEqual(response, domainSearchDomainResponse)
                
            case .Failure(let error):
                NSLog("guessFormat failure error=\(String(describing: error))")
                XCTAssertTrue(false)
            }
        }

        wait(for: [domainRequestExpectation], timeout: 60)
    }
    
    // MARK: File Status
    func testFileStatus() {
        let fileId = "file_id"
        let apiEndpoint = URL(
            string: "\(ZeroBounceSDK.shared.bulkApiBaseUrl)/filestatus?api_key=\(ZeroBounceSDK.shared.apiKey!)&file_id=\(fileId)"
        )!
        
        let fileStatusResponse = ZBFileStatusResponse(
            success: true, message: nil, fileId: "fileId", fileName: "fileName",
            uploadDate: "date", fileStatus: "Completed",
            filePhase2Status: "N/A",
            completePercentage: "100%", errorReason: nil, returnUrl: nil
        )

        let mockedData = try! JSONEncoder().encode(fileStatusResponse)
        let mock = Mock(url: apiEndpoint, dataType: .json, statusCode: 200, data: [.get: mockedData])
        mock.register()

        let requestExpectation = expectation(description: "Request should finish")
        ZeroBounceSDK.shared.fileStatus(fileId: fileId) { result in
            defer { requestExpectation.fulfill() }
            switch result {
            case .Success(let response):
                NSLog("validate success response=\(response)")
                XCTAssertEqual(response, fileStatusResponse)
                
            case .Failure(let error):
                NSLog("validate failure error=\(String(describing: error))")
                XCTAssertTrue(false)
            }
        }

        wait(for: [requestExpectation], timeout: 60)
    }
    
    func testScoringFileStatus() {
        let fileId = "file_id"
        let apiEndpoint = URL(
            string: "\(ZeroBounceSDK.shared.bulkApiScoringBaseUrl)/filestatus?api_key=\(ZeroBounceSDK.shared.apiKey!)&file_id=\(fileId)"
        )!
        
        let fileStatusResponse = ZBFileStatusResponse(
            success: true, message: nil, fileId: "fileId", fileName: "fileName",
            uploadDate: "date", fileStatus: "Completed",
            filePhase2Status: nil,
            completePercentage: "100%", errorReason: nil, returnUrl: nil
        )

        let mockedData = try! JSONEncoder().encode(fileStatusResponse)
        let mock = Mock(url: apiEndpoint, dataType: .json, statusCode: 200, data: [.get: mockedData])
        mock.register()

        let requestExpectation = expectation(description: "Request should finish")
        ZeroBounceSDK.shared.scoringFileStatus(fileId: fileId) { result in
            defer { requestExpectation.fulfill() }
            switch result {
            case .Success(let response):
                NSLog("validate success response=\(response)")
                XCTAssertEqual(response, fileStatusResponse)
                
            case .Failure(let error):
                NSLog("validate failure error=\(String(describing: error))")
                XCTAssertTrue(false)
            }
        }

        wait(for: [requestExpectation], timeout: 60)
    }
    
    // MARK: Delete File
    func testDeleteFile() {
        let fileId = "file_id"
        let apiEndpoint = URL(
            string: "\(ZeroBounceSDK.shared.bulkApiBaseUrl)/deletefile?api_key=\(ZeroBounceSDK.shared.apiKey!)&file_id=\(fileId)"
        )!
        
        let fileDeleteResponse = ZBDeleteFileResponse(success: true, message: nil, fileName: fileId, fileId: fileId)
        let mockedData = try! JSONEncoder().encode(fileDeleteResponse)
        let mock = Mock(url: apiEndpoint, dataType: .json, statusCode: 200, data: [.get: mockedData])
        mock.register()

        let requestExpectation = expectation(description: "Request should finish")
        ZeroBounceSDK.shared.deleteFile(fileId: fileId) { result in
            defer { requestExpectation.fulfill() }
            switch result {
            case .Success(let response):
                NSLog("validate success response=\(response)")
                XCTAssertEqual(response, fileDeleteResponse)
                
            case .Failure(let error):
                NSLog("validate failure error=\(String(describing: error))")
                XCTAssertTrue(false)
            }
        }

        wait(for: [requestExpectation], timeout: 60)
    }
    
    func testScoringDeleteFile() {
        let fileId = "file_id"
        let apiEndpoint = URL(
            string: "\(ZeroBounceSDK.shared.bulkApiScoringBaseUrl)/deletefile?api_key=\(ZeroBounceSDK.shared.apiKey!)&file_id=\(fileId)"
        )!
        
        let fileDeleteResponse = ZBDeleteFileResponse(success: true, message: nil, fileName: fileId, fileId: fileId)
        let mockedData = try! JSONEncoder().encode(fileDeleteResponse)
        let mock = Mock(url: apiEndpoint, dataType: .json, statusCode: 200, data: [.get: mockedData])
        mock.register()

        let requestExpectation = expectation(description: "Request should finish")
        ZeroBounceSDK.shared.scoringDeleteFile(fileId: fileId) { result in
            defer { requestExpectation.fulfill() }
            switch result {
            case .Success(let response):
                NSLog("validate success response=\(response)")
                XCTAssertEqual(response, fileDeleteResponse)
                
            case .Failure(let error):
                NSLog("validate failure error=\(String(describing: error))")
                XCTAssertTrue(false)
            }
        }

        wait(for: [requestExpectation], timeout: 60)
    }
    
    // MARK: Get File
    func testGetFile() {
        let fileId = "fileId"
        let apiEndpoint = URL(
            string: "\(ZeroBounceSDK.shared.bulkApiBaseUrl)/getfile?api_key=\(ZeroBounceSDK.shared.apiKey!)&file_id=\(fileId)"
        )!
        
        // getfile answers with the file itself; a JSON body or content type
        // would be an error. Mocker has no text/csv, so a download type.
        let mockedData = Data("email,status\nexample@gmail.com,valid\n".utf8)
        let mock = Mock(url: apiEndpoint, dataType: .zip, statusCode: 200, data: [.get: mockedData])
        mock.register()

        let requestExpectation = expectation(description: "Request should finish")
        ZeroBounceSDK.shared.getFile(fileId: fileId) { result in
            defer { requestExpectation.fulfill() }
            switch result {
            case .Success(let response):
                NSLog("validate success response=\(response)")
                XCTAssertTrue(response.localFilePath != nil)
                
            case .Failure(let error):
                NSLog("validate failure error=\(String(describing: error))")
                XCTAssertTrue(false)
            }
        }

        wait(for: [requestExpectation], timeout: 60)
    }
    
    func testScoringGetFile() {
        let fileId = "fileId"
        let apiEndpoint = URL(
            string: "\(ZeroBounceSDK.shared.bulkApiScoringBaseUrl)/getfile?api_key=\(ZeroBounceSDK.shared.apiKey!)&file_id=\(fileId)"
        )!
        
        // getfile answers with the file itself; a JSON body or content type
        // would be an error. Mocker has no text/csv, so a download type.
        let mockedData = Data("email,status\nexample@gmail.com,valid\n".utf8)
        let mock = Mock(url: apiEndpoint, dataType: .zip, statusCode: 200, data: [.get: mockedData])
        mock.register()

        let requestExpectation = expectation(description: "Request should finish")
        ZeroBounceSDK.shared.scoringGetFile(fileId: fileId) { result in
            defer { requestExpectation.fulfill() }
            switch result {
            case .Success(let response):
                NSLog("validate success response=\(response)")
                XCTAssertTrue(response.localFilePath != nil)
                
            case .Failure(let error):
                NSLog("validate failure error=\(String(describing: error))")
                XCTAssertTrue(false)
            }
        }

        wait(for: [requestExpectation], timeout: 60)
    }
    
    // MARK: Send File
    func testSendFile() {
        let bundle = Bundle(for: type(of: self))
        let filePath = bundle.path(forResource: "test", ofType: "txt")!
        let apiEndpoint = URL(string: "\(ZeroBounceSDK.shared.bulkApiBaseUrl)/sendfile")!
        
        let sendFileResponse = ZBSendFileResponse(success: true, message: nil, fileName: "fileName", fileId: "fileId")
        let mockedData = try! JSONEncoder().encode(sendFileResponse)
        let mock = Mock(url: apiEndpoint, dataType: .json, statusCode: 200, data: [.post: mockedData])
        mock.register()

        let requestExpectation = expectation(description: "Request should finish")
        ZeroBounceSDK.shared.sendFile(filePath: filePath, emailAddressColumn: 1) { result in
            defer { requestExpectation.fulfill() }
            switch result {
            case .Success(let response):
                NSLog("validate success response=\(response)")
                XCTAssertEqual(response, sendFileResponse)
                
            case .Failure(let error):
                NSLog("validate failure error=\(String(describing: error))")
                XCTAssertTrue(false)
            }
        }

        wait(for: [requestExpectation], timeout: 60)
    }
    
    func testSendFileNotInitializedError() {
        ZeroBounceSDK.shared.apiKey = nil
        let bundle = Bundle(for: type(of: self))
        let filePath = bundle.path(forResource: "test", ofType: "txt")!
        let apiEndpoint = URL(string: "\(ZeroBounceSDK.shared.bulkApiBaseUrl)/sendfile")!
        
        let sendFileResponse = ZBSendFileResponse(success: false, message: nil, fileName: "fileName", fileId: "fileId")
        let mockedData = try! JSONEncoder().encode(sendFileResponse)
        let mock = Mock(url: apiEndpoint, dataType: .json, statusCode: 200, data: [.post: mockedData])
        mock.register()

        let requestExpectation = expectation(description: "Request should finish")
        ZeroBounceSDK.shared.sendFile(filePath: filePath, emailAddressColumn: 1) { result in
            defer { requestExpectation.fulfill() }
            switch result {
            case .Success(let response):
                NSLog("validate success response=\(response)")
                XCTAssertTrue(false)
                
            case .Failure(let error):
                NSLog("validate failure error=\(String(describing: error))")
                switch error as? ZBError {
                case .notInitialized:
                    XCTAssertTrue(true)
                    
                default:
                    XCTAssertTrue(false)
                }
            }
        }

        wait(for: [requestExpectation], timeout: 60)
    }
    
    func testScoringSendFile() {
        let bundle = Bundle(for: type(of: self))
        let filePath = bundle.path(forResource: "test", ofType: "txt")!
        let apiEndpoint = URL(string: "\(ZeroBounceSDK.shared.bulkApiScoringBaseUrl)/sendfile")!
        
        let sendFileResponse = ZBSendFileResponse(success: true, message: nil, fileName: "fileName", fileId: "fileId")
        let mockedData = try! JSONEncoder().encode(sendFileResponse)
        let mock = Mock(url: apiEndpoint, dataType: .json, statusCode: 200, data: [.post: mockedData])
        mock.register()

        let requestExpectation = expectation(description: "Request should finish")
        ZeroBounceSDK.shared.scoringSendFile(filePath: filePath, emailAddressColumn: 1) { result in
            defer { requestExpectation.fulfill() }
            switch result {
            case .Success(let response):
                NSLog("validate success response=\(response)")
                XCTAssertEqual(response, sendFileResponse)
                
            case .Failure(let error):
                NSLog("validate failure error=\(String(describing: error))")
                XCTAssertTrue(false)
            }
        }

        wait(for: [requestExpectation], timeout: 60)
    }
    
    func testScoringSendFileNotInitializedError() {
        ZeroBounceSDK.shared.apiKey = nil
        let bundle = Bundle(for: type(of: self))
        let filePath = bundle.path(forResource: "test", ofType: "txt")!
        let apiEndpoint = URL(string: "\(ZeroBounceSDK.shared.bulkApiScoringBaseUrl)/sendfile")!
        
        let sendFileResponse = ZBSendFileResponse(success: false, message: nil, fileName: "fileName", fileId: "fileId")
        let mockedData = try! JSONEncoder().encode(sendFileResponse)
        let mock = Mock(url: apiEndpoint, dataType: .json, statusCode: 200, data: [.post: mockedData])
        mock.register()

        let requestExpectation = expectation(description: "Request should finish")
        ZeroBounceSDK.shared.scoringSendFile(filePath: filePath, emailAddressColumn: 1) { result in
            defer { requestExpectation.fulfill() }
            switch result {
            case .Success(let response):
                NSLog("validate success response=\(response)")
                XCTAssertTrue(false)
                
            case .Failure(let error):
                NSLog("validate failure error=\(String(describing: error))")
                switch error as? ZBError {
                case .notInitialized:
                    XCTAssertTrue(true)
                    
                default:
                    XCTAssertTrue(false)
                }
            }
        }

        wait(for: [requestExpectation], timeout: 60)
    }
    
    func testGetFileJsonErrorWithHttp200() {
        let fileId = "fileId"
        let apiKey = ZeroBounceSDK.shared.apiKey!
        var comp = URLComponents(string: "\(ZeroBounceSDK.shared.bulkApiBaseUrl)/getfile")
        comp?.queryItems = [
            URLQueryItem(name: "api_key", value: apiKey),
            URLQueryItem(name: "file_id", value: fileId)
        ]
        let apiEndpoint = comp!.url!
        let errJson = "{\"success\":false,\"message\":\"Phase 2 download types are only available when phase 2 is enabled for this file.\"}".data(using: .utf8)!
        let mock = Mock(url: apiEndpoint, dataType: .json, statusCode: 200, data: [.get: errJson])
        mock.register()

        let requestExpectation = expectation(description: "Request should finish")
        ZeroBounceSDK.shared.getFile(fileId: fileId) { result in
            defer { requestExpectation.fulfill() }
            switch result {
            case .Success:
                XCTFail("expected failure")
            case .Failure(let error):
                guard let zbe = error as? ZBError else {
                    XCTFail("wrong error type")
                    return
                }
                // LIVE: a "success": false field on an HTTP 200 is a
                // failure, and the status it came back with is kept.
                guard case .httpError(let message, let statusCode) = zbe else {
                    XCTFail("expected httpError")
                    return
                }
                XCTAssertTrue(message.contains("Phase 2"), message)
                XCTAssertEqual(statusCode, 200)
            }
        }
        wait(for: [requestExpectation], timeout: 60)
    }
    
    func testGetFileWithOptions_IncludesDownloadTypeAndActivityData() {
        let fileId = "abc-id"
        let apiKey = ZeroBounceSDK.shared.apiKey!
        var comp = URLComponents(string: "\(ZeroBounceSDK.shared.bulkApiBaseUrl)/getfile")
        comp?.queryItems = [
            URLQueryItem(name: "api_key", value: apiKey),
            URLQueryItem(name: "file_id", value: fileId),
            URLQueryItem(name: "download_type", value: "combined"),
            URLQueryItem(name: "activity_data", value: "true")
        ]
        let apiEndpoint = comp!.url!
        // getfile answers with the file itself; a JSON body or content type
        // would be an error. Mocker has no text/csv, so a download type.
        let mockedData = Data("email,status\nexample@gmail.com,valid\n".utf8)
        let mock = Mock(url: apiEndpoint, dataType: .zip, statusCode: 200, data: [.get: mockedData])
        mock.register()

        let requestExpectation = expectation(description: "Request should finish")
        let opts = ZBGetFileOptions(downloadType: .combined, activityData: true)
        ZeroBounceSDK.shared.getFile(fileId: fileId, options: opts) { result in
            defer { requestExpectation.fulfill() }
            switch result {
            case .Success(let response):
                XCTAssertNotNil(response.localFilePath)
            case .Failure:
                XCTFail("unexpected failure")
            }
        }
        wait(for: [requestExpectation], timeout: 60)
    }
    
    func testScoringGetFileWithOptions_DoesNotAppendActivityData() {
        let fileId = "id-1"
        let apiKey = ZeroBounceSDK.shared.apiKey!
        var comp = URLComponents(string: "\(ZeroBounceSDK.shared.bulkApiScoringBaseUrl)/getfile")
        comp?.queryItems = [
            URLQueryItem(name: "api_key", value: apiKey),
            URLQueryItem(name: "file_id", value: fileId),
            URLQueryItem(name: "download_type", value: "phase_2")
        ]
        let apiEndpoint = comp!.url!
        // getfile answers with the file itself; a JSON body or content type
        // would be an error. Mocker has no text/csv, so a download type.
        let mockedData = Data("email,status\nexample@gmail.com,valid\n".utf8)
        let mock = Mock(url: apiEndpoint, dataType: .zip, statusCode: 200, data: [.get: mockedData])
        mock.register()

        let requestExpectation = expectation(description: "Request should finish")
        let opts = ZBGetFileOptions(downloadType: .phase2, activityData: true)
        ZeroBounceSDK.shared.scoringGetFile(fileId: fileId, options: opts) { result in
            defer { requestExpectation.fulfill() }
            switch result {
            case .Success(let response):
                XCTAssertNotNil(response.localFilePath)
            case .Failure:
                XCTFail("unexpected failure")
            }
        }
        wait(for: [requestExpectation], timeout: 60)
    }
}

struct OfflineRecord {
    let method: String
    let host: String
    /// `URL.path` is percent-decoded, so a %2F in a segment reads as a slash.
    let path: String
    /// The percent-encoded path, which is what goes on the wire.
    let rawPath: String
    let apiKey: String
    let query: String
    let body: String
    /// The Authorization or API-Key header the request carried, or "".
    let authHeader: String
    /// The timeout the request was built with.
    let timeout: TimeInterval
}

/// A secret as JSON serializers write it inside a string, worked out
/// apart from the SDK's own list: Foundation's (`\"` and `\/`), the same
/// without `\/`, and .NET's System.Text.Json (`"`, `+`, `<`, `>`, `&`, `'`
/// and non-ASCII as `\uXXXX`) in upper and lower case hex.
func jsonEscapedEchoes(_ secret: String) -> [String] {
    var forms: [String] = []
    if let data = try? JSONSerialization.data(withJSONObject: [secret]),
       let text = String(data: data, encoding: .utf8) {
        let inner = String(text.dropFirst(2).dropLast(2))
        forms.append(inner)
        forms.append(inner.replacingOccurrences(of: "\\/", with: "/"))
    }
    for format in ["\\u%04X", "\\u%04x"] {
        var dotnet = ""
        for unit in secret.utf16 {
            if unit == 0x5C {
                dotnet += "\\\\"
            } else if unit < 0x20 || unit > 0x7E || "\"+<>&'`".utf16.contains(unit) {
                dotnet += String(format: format, UInt32(unit))
            } else {
                dotnet += String(UnicodeScalar(UInt8(unit)))
            }
        }
        forms.append(dotnet)
    }
    return forms
}

/// Each form of `secret` (as sent, and each JSON-escaped form) as a server
/// that echoes a URL-encoded request may write it: loosely encoded (a query
/// string), strictly encoded, and form-encoded with "+" for a space.
func urlEncodedEchoes(_ secret: String) -> [String] {
    var strict = CharacterSet.alphanumerics
    strict.insert(charactersIn: "-._~")
    var forms: [String] = []
    for base in [secret] + jsonEscapedEchoes(secret) {
        forms.append(base.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? base)
        let encoded = base.addingPercentEncoding(withAllowedCharacters: strict) ?? base
        forms.append(encoded)
        forms.append(encoded.replacingOccurrences(of: "%20", with: "+"))
    }
    return forms
}

final class OfflineURLProtocol: URLProtocol {
    static var enabled = false
    static var records: [OfflineRecord] = []
    static let lock = NSLock()
    /// When set, every request gets this answer instead of the one its key
    /// picks. Set and cleared under `lock`.
    static var scripted: (status: Int, contentType: String, body: Data)?
    /// Extra headers on the scripted answer (a Content-Disposition). Set and
    /// cleared under `lock`.
    static var scriptedHeaders: [String: String] = [:]

    override class func canInit(with request: URLRequest) -> Bool { enabled }
    override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }

    override func startLoading() {
        let url = request.url!
        let method = request.httpMethod ?? "GET"
        let bodyData = OfflineURLProtocol.bodyData(from: request)
        let body = String(data: bodyData, encoding: .utf8) ?? ""
        let items = URLComponents(url: url, resolvingAgainstBaseURL: false)?.queryItems ?? []
        func query(_ name: String) -> String {
            items.first { $0.name == name }?.value ?? ""
        }
        var apiKey = query("api_key")
        if apiKey.isEmpty, let range = body.range(of: "api_key=") {
            let rest = body[range.upperBound...]
            apiKey = String(rest.prefix { $0 != "&" }).removingPercentEncoding ?? ""
        }
        if apiKey.isEmpty, let data = body.data(using: .utf8),
           let object = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
           let key = object["api_key"] as? String {
            apiKey = key
        }
        if apiKey.isEmpty, let range = body.range(of: "name=\"api_key\"") {
            let rest = body[range.upperBound...]
            // A multipart value ends at the CRLF before the next boundary.
            // Swift reads "\r\n" as one Character, so the terminator has to be
            // searched for rather than scanned past one scalar at a time.
            if let blank = rest.range(of: "\r\n\r\n"),
               let end = rest[blank.upperBound...].range(of: "\r\n") {
                apiKey = String(rest[blank.upperBound..<end.lowerBound])
            }
        }
        // The Inbox Placement Tester and the Warmup API carry the key in a
        // header instead of a parameter.
        var authHeader = ""
        if let bearer = request.value(forHTTPHeaderField: "Authorization") {
            authHeader = bearer
            if apiKey.isEmpty, bearer.hasPrefix("Bearer ") {
                apiKey = String(bearer.dropFirst(7))
            }
        } else if let warmup = request.value(forHTTPHeaderField: "API-Key") {
            authHeader = "API-Key: " + warmup
            if apiKey.isEmpty { apiKey = warmup }
        }
        let record = OfflineRecord(
            method: method,
            host: url.host ?? "",
            path: url.path,
            rawPath: URLComponents(url: url, resolvingAgainstBaseURL: false)?.percentEncodedPath ?? url.path,
            apiKey: apiKey,
            query: url.query ?? "",
            body: body,
            authHeader: authHeader,
            timeout: request.timeoutInterval
        )
        OfflineURLProtocol.lock.lock()
        OfflineURLProtocol.records.append(record)
        let scripted = OfflineURLProtocol.scripted
        let scriptedHeaders = OfflineURLProtocol.scriptedHeaders
        OfflineURLProtocol.lock.unlock()
        if let scripted = scripted {
            let response = HTTPURLResponse(url: url, statusCode: scripted.status, httpVersion: "HTTP/1.1", headerFields:
                scriptedHeaders.merging(["Content-Type": scripted.contentType]) { _, type in type })!
            client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
            client?.urlProtocol(self, didLoad: scripted.body)
            client?.urlProtocolDidFinishLoading(self)
            return
        }
        usleep(UInt32(Int.random(in: 0...20) * 1000))

        // A redirect to another host. Handed to the session the way a real
        // HTTP loader would, so a session that follows it sends a second
        // request, to /followed, which is recorded like any other.
        if apiKey.hasPrefix("redirect-") && !url.path.hasPrefix("/followed") {
            let target = URL(string: "https://elsewhere.example/followed?api_key=\(apiKey)")!
            let redirect = HTTPURLResponse(url: url, statusCode: 302, httpVersion: "HTTP/1.1", headerFields: [
                "Location": target.absoluteString
            ])!
            client?.urlProtocol(self, wasRedirectedTo: URLRequest(url: target), redirectResponse: redirect)
            client?.urlProtocol(self, didReceive: redirect, cacheStoragePolicy: .notAllowed)
            client?.urlProtocol(self, didLoad: Data())
            client?.urlProtocolDidFinishLoading(self)
            return
        }

        let (status, type, payload) = OfflineURLProtocol.answer(record)
        let response = HTTPURLResponse(url: url, statusCode: status, httpVersion: "HTTP/1.1", headerFields: [
            "Content-Type": type
        ])!
        client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
        client?.urlProtocol(self, didLoad: payload)
        client?.urlProtocolDidFinishLoading(self)
    }

    override func stopLoading() {}

    private static func bodyData(from request: URLRequest) -> Data {
        if let body = request.httpBody { return body }
        guard let stream = request.httpBodyStream else { return Data() }
        stream.open()
        defer { stream.close() }
        var data = Data()
        let buffer = UnsafeMutablePointer<UInt8>.allocate(capacity: 4096)
        defer { buffer.deallocate() }
        while stream.hasBytesAvailable {
            let count = stream.read(buffer, maxLength: 4096)
            if count <= 0 { break }
            data.append(buffer, count: count)
        }
        return data
    }

    private static func htmlPage() -> Data {
        var page = "<!DOCTYPE html><html><head><title>Access denied | zerobounce.net | Zero Bounce</title></head><body>"
        for _ in 0..<20000 { page += "<p>blocked</p>" }
        page += "</body></html>"
        return Data(page.utf8)
    }

    private static func answer(_ request: OfflineRecord) -> (Int, String, Data) {
        let key = request.apiKey
        // A server or proxy that quotes the key back in its error body: as
        // JSON on a 200, as "success": false on a 200, as plain text quoting
        // the request URL (key percent-encoded) on a 400, and as JSON on a 400.
        if key.hasPrefix("echo-") {
            let quotedUrl = "https://\(request.host)\(request.rawPath)?api_key="
                + (key.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? key)
            func json(_ object: [String: Any]) -> Data {
                (try? JSONSerialization.data(withJSONObject: object)) ?? Data()
            }
            if key.hasPrefix("echo-200-error-") {
                return (200, "application/json", json(["error": "Invalid API key \(key)"]))
            }
            if key.hasPrefix("echo-200-success-false-") {
                return (200, "application/json", json(["success": false, "message": "No file for key \(key)"]))
            }
            if key.hasPrefix("echo-400-text-") {
                return (400, "text/plain", Data("Bad request: \(quotedUrl)".utf8))
            }
            if key.hasPrefix("echo-400-json-") {
                return (400, "application/json", json(["error": "Invalid API key \(key)"]))
            }
            // A plain-text 400 quoting the key, and any SMTP password sent,
            // only in their JSON-escaped forms, as a proxy echoing a JSON
            // request or a serialized error would.
            if key.hasPrefix("echo-400-escaped-") {
                var secrets = [key]
                if let object = try? JSONSerialization.jsonObject(with: Data(request.body.utf8)) as? [String: Any],
                   let password = object["password"] as? String {
                    secrets.append(password)
                }
                let echoes = (secrets.flatMap(jsonEscapedEchoes) + secrets.flatMap(urlEncodedEchoes))
                    .joined(separator: " ; ")
                return (400, "text/plain", Data("Bad request: \(echoes)".utf8))
            }
        }
        if key.hasPrefix("html-403-") || key.hasPrefix("html-200-") {
            return (key.hasPrefix("html-403-") ? 403 : 200, "text/html", htmlPage())
        }
        if key.hasPrefix("empty-") { return (200, "application/json", Data()) }
        if key.hasPrefix("malformed-") {
            return (200, "application/json", Data(("<<<not-json>>>" + String(repeating: "x", count: 5000)).utf8))
        }
        // LIVE (2026-11-11): what an invalid or drained key gets back, each
        // with an HTTP 200 and no "success" field.
        if key.hasPrefix("dead-key-") {
            let path = request.path
            var body = #"{"error":"Invalid API key or your account ran out of credits"}"#
            if path.contains("guessformat") {
                body = #"{"Message":"Invalid API key or your account ran out of credits"}"#
            } else if path.contains("filters") {
                body = #"{  "Error": "Invalid API key or your account ran out of credits"}"#
            } else if path.contains("getapiusage") {
                body = #"{"error":"Invalid API key"}"#
            } else if path.contains("getcredits") {
                body = #"{"Credits":"-1"}"#
            }
            return (200, "application/json", Data(body.utf8))
        }
        // LIVE: a repeated greylisted validate answers a bare Message while
        // the retry runs. It is a result, not an error.
        if key.hasPrefix("greylist-") && request.path.hasSuffix("/validate") {
            return (200, "application/json",
                    Data(#"{"Message":"Greylist validation still in progress, please try again later."}"#.utf8))
        }
        if key.hasPrefix("filter-message-") && request.path.contains("filters") {
            return (200, "application/json", Data(#"{"Message":"Filter has been added."}"#.utf8))
        }
        if key.hasPrefix("getfile-message-") && request.path.contains("getfile") {
            // What getfile answers while the file is still being processed:
            // a JSON message on an HTTP 200, with a download content type.
            return (200, "application/octet-stream", Data(#"{"message":"File is still processing"}"#.utf8))
        }
        if key.hasPrefix("getfile-Message-") && request.path.contains("getfile") {
            return (200, "application/json", Data(#"{"Message":"File is still processing"}"#.utf8))
        }
        if key.hasPrefix("success-false") {
            return (200, "application/json", Data(#"{"success":false,"message":"File cannot be found."}"#.utf8))
        }
        // What each call would take for its result, under its own content
        // type, and the same bodies sent as text/html.
        if key.hasPrefix("typed-ok-") || key.hasPrefix("html-type-ok-") {
            let (type, body) = CutShortServer.answer(request.path)
            return (200, key.hasPrefix("typed-ok-") ? type : "text/html", body)
        }
        // A file bigger than the write limit the D4 test sets.
        if key.hasPrefix("big-file-") && request.path.contains("getfile") {
            let rows = (0..<400).map { "row\($0)@example.com,valid" }.joined(separator: "\n")
            return (200, "application/octet-stream", Data("email,status\n\(rows)\n".utf8))
        }
        if key.hasPrefix("cf-json-") {
            let json = #"{"type":"https://developers.cloudflare.com/support/error-1020/","title":"Error 1020: Access denied","status":403,"error_code":1020,"cloudflare_error":true}"#
            return (403, "application/json", Data(json.utf8))
        }
        // A 200 to a download that is not a file but does not look like the
        // usual error: an HTML page whose body has no tags a body check
        // would see, JSON that is not an object, and each kind under the
        // other's content type.
        if key.hasPrefix("dl-html-bare-") {
            return (200, "text/html; charset=UTF-8", Data("<p>Access denied by proxy</p>".utf8))
        }
        if key.hasPrefix("dl-html-json-") {
            return (200, "text/html", Data(#"{"a":1}"#.utf8))
        }
        if key.hasPrefix("dl-html-plain-") {
            return (200, "text/html", Data("Access denied by proxy".utf8))
        }
        if key.hasPrefix("dl-json-array-") {
            return (200, "application/json", Data(#"["error"]"#.utf8))
        }
        if key.hasPrefix("dl-json-type-") {
            return (200, "application/json; charset=utf-8", Data("email,status\na@example.com,valid\n".utf8))
        }
        if key.hasPrefix("dl-json-csv-") {
            return (200, "text/csv", Data(#"["File is still processing"]"#.utf8))
        }
        // A 2xx in plain text, as a proxy or a misrouted request may answer.
        if key.hasPrefix("plain-200-") {
            return (200, "text/plain", Data("Your request has been queued.".utf8))
        }
        if request.path.contains("/api/v1/warmup/") {
            // The Warmup endpoints answer with different shapes: an object, a
            // bare number, and CSV for the two downloads.
            if key.hasPrefix("warm-empty") { return (204, "application/json", Data()) }
            // "warm-echo-<shape>-...": a 200 that is not the JSON or CSV the
            // call expects, quoting the key (as sent, percent-encoded in a
            // URL, JSON-escaped) and the request body with any SMTP password
            // in it, both as sent and as it reads in JSON.
            if key.hasPrefix("warm-echo-") {
                var password = ""
                if let object = try? JSONSerialization.jsonObject(with: Data(request.body.utf8)) as? [String: Any],
                   let value = object["password"] as? String {
                    password = value
                }
                let encoded = key.addingPercentEncoding(withAllowedCharacters: .alphanumerics) ?? key
                let echo = "key \(key) url https://\(request.host)\(request.rawPath)?api_key=\(encoded) "
                    + "json \(jsonEscapedEchoes(key).joined(separator: " ")) password \(password) "
                    + "\(jsonEscapedEchoes(password).joined(separator: " ")) body \(request.body)"
                if key.hasPrefix("warm-echo-text-") {
                    return (200, "text/plain", Data("Unexpected request: \(echo)".utf8))
                }
                let page = "<!DOCTYPE html><html><head><title>Denied: \(echo)</title></head><body>\(echo)</body></html>"
                // An HTML page by content type, and one served as CSV.
                return (200, key.hasPrefix("warm-echo-htmlcsv-") ? "text/csv" : "text/html", Data(page.utf8))
            }
            // A CSV download answered with nothing, or only blank lines.
            if key.hasPrefix("warm-csv-empty") { return (200, "text/csv", Data()) }
            if key.hasPrefix("warm-csv-blank") { return (200, "text/csv", Data("\n  \r\n".utf8)) }
            if key.hasPrefix("warm-json-download") {
                return (200, "application/json", Data(#"{"detail":"nothing here"}"#.utf8))
            }
            if key.hasPrefix("warm-500") {
                return (500, "application/json", Data(#"{"detail":"login failed for sekrit"}"#.utf8))
            }
            if key.hasPrefix("warm-404") {
                return (404, "application/json", Data(#"{"detail":"Not found."}"#.utf8))
            }
            if request.path.hasSuffix("/seeds/download") {
                return (200, "text/csv", Data("seed,provider\na@example.com,gmail\n".utf8))
            }
            if request.path.hasSuffix("/statistics/download") {
                return (200, "text/csv", Data("date,sent\n2026-10-01,10\n".utf8))
            }
            if request.path.hasSuffix("/seed-count") {
                return (200, "application/json", Data("42".utf8))
            }
            return (200, "application/json", Data(#"{"ok":true}"#.utf8))
        }
        if key.hasPrefix("ipt-detail") {
            // The Inbox Placement Tester is a Django REST framework app and
            // reports errors under "detail".
            return (404, "application/json", Data(#"{"detail":"Inbox placement test not found."}"#.utf8))
        }
        if key.hasPrefix("ipt-empty-") && request.path.contains("/api/ipt") {
            // "ipt-empty-<status>-...": that status with no body at all, the
            // way a DELETE can answer.
            let status = Int(key.split(separator: "-")[2]) ?? 200
            return (status, "application/json", Data())
        }
        if key.hasPrefix("double-error-") {
            return (400, "text/plain", Data("Error: Error: api_key is invalid".utf8))
        }
        if request.path.contains("validatebatch") && key.hasPrefix("batch-account-") {
            let json = #"{"email_batch":[],"errors":[{"error":"Invalid API Key or your account ran out of credits","email_address":"all"}]}"#
            return (200, "application/json", Data(json.utf8))
        }
        if request.path.contains("validatebatch") && key.hasPrefix("batch-partial-") {
            let json = #"{"email_batch":[{"address":"good@example.com","status":"valid","processed_at":"2010-01-01"}],"errors":[{"error":"Invalid email address","email_address":"bad@"}]}"#
            return (200, "application/json", Data(json.utf8))
        }
        if request.path.contains("getfile") {
            return (200, "application/octet-stream", Data("email\n\(key)@example.com\n".utf8))
        }
        if request.path.contains("getcredits") {
            return (200, "application/json", Data("{\"Credits\":\"7\"}".utf8))
        }
        if request.path.hasSuffix("/validate") {
            let json = "{\"address\":\"\(key)\",\"status\":\"valid\",\"processed_at\":\"2010-01-01\"}"
            return (200, "application/json", Data(json.utf8))
        }
        if request.path.contains("validatebatch") {
            let json = "{\"email_batch\":[{\"address\":\"\(key)\",\"status\":\"valid\",\"processed_at\":\"2010-01-01\"}],\"errors\":[]}"
            return (200, "application/json", Data(json.utf8))
        }
        if request.path.contains("/scoring") && !request.path.contains("sendfile") && !request.path.contains("getfile") {
            let json = "{\"email\":\"\(key)\",\"score\":10}"
            return (200, "application/json", Data(json.utf8))
        }
        let json = "{\"success\":true,\"message\":\"ok\",\"file_id\":\"\(key)\",\"file_name\":\"f.csv\",\"email\":\"\(key)\",\"domain\":\"\(key)\"}"
        return (200, "application/json", Data(json.utf8))
    }
}

final class OfflineApiTests: XCTestCase {
    private var liveSession: URLSession!

    override func setUp() {
        super.setUp()
        OfflineURLProtocol.enabled = true
        OfflineURLProtocol.records = []
        URLProtocol.registerClass(OfflineURLProtocol.self)
        // The SDK no longer uses URLSession.shared, because a shared session
        // cannot refuse a redirect; the stub goes on its session instead.
        liveSession = ZeroBounceSDK.urlSession
        ZeroBounceSDK.urlSession = ZeroBounceSDK.makeSession(protocolClasses: [OfflineURLProtocol.self])
    }

    override func tearDown() {
        OfflineURLProtocol.enabled = false
        URLProtocol.unregisterClass(OfflineURLProtocol.self)
        ZeroBounceSDK.urlSession = liveSession
        super.tearDown()
    }

    private func onlyRequest() -> OfflineRecord {
        XCTAssertEqual(OfflineURLProtocol.records.count, 1)
        return OfflineURLProtocol.records[0]
    }

    private func shortMessage(_ error: Error) -> String {
        let text = (error as? LocalizedError)?.errorDescription ?? error.localizedDescription
        XCTAssertLessThan(text.count, 500, text)
        XCTAssertNil(text.range(of: "<html"))
        XCTAssertNil(text.range(of: "Error: Error:"))
        return text
    }

    func testOfflineCreditsValidateAndBatch() {
        let sdk = ZeroBounceSDK()
        sdk.initialize(apiKey: "credits-key")
        let exp = expectation(description: "credits")
        sdk.getCredits { result in
            if case .Success(let response) = result {
                XCTAssertEqual(response.credits, "7")
            } else { XCTFail("credits") }
            exp.fulfill()
        }
        wait(for: [exp], timeout: 5)
        let credits = onlyRequest()
        XCTAssertEqual(credits.method, "GET")
        XCTAssertEqual(credits.host, "api.zerobounce.net")
        XCTAssertEqual(credits.path, "/v2/getcredits")
        XCTAssertEqual(credits.apiKey, "credits-key")

        OfflineURLProtocol.records = []
        sdk.initialize(apiKey: "validate-key")
        let options = ZBValidateOptions(activityData: false, verifyPlus: true)
        let validate = expectation(description: "validate")
        sdk.validate(email: "person@example.com", ipAddress: "", options: options) { result in
            if case .Success(let response) = result {
                XCTAssertEqual(response.address, "validate-key")
            } else { XCTFail("validate") }
            validate.fulfill()
        }
        wait(for: [validate], timeout: 5)
        let validated = onlyRequest()
        XCTAssertEqual(validated.path, "/v2/validate")
        XCTAssertTrue(validated.query.contains("activity_data=false"))
        XCTAssertTrue(validated.query.contains("verify_plus=true"))
        XCTAssertFalse(validated.query.contains("timeout="))

        OfflineURLProtocol.records = []
        let posted = expectation(description: "post")
        sdk.validate(email: "person@example.com", ipAddress: "203.0.113.5", options: ZBValidateOptions(timeout: 15, usePost: true)) { _ in
            posted.fulfill()
        }
        wait(for: [posted], timeout: 5)
        let post = onlyRequest()
        XCTAssertEqual(post.method, "POST")
        XCTAssertTrue(post.body.contains("timeout=15"))
        XCTAssertFalse(post.body.contains("activity_data"))

        OfflineURLProtocol.records = []
        sdk.initialize(apiKey: "batch-key")
        let batch = expectation(description: "batch")
        sdk.validateBatch(emails: [
            ["email_address": "a@example.com", "ip_address": ""],
            ["email_address": "b@example.com", "ip_address": "203.0.113.9"]
        ]) { result in
            if case .Success(let response) = result {
                XCTAssertEqual(response.emailBatch.first?.address, "batch-key")
            } else { XCTFail("batch") }
            batch.fulfill()
        }
        wait(for: [batch], timeout: 5)
        let batched = onlyRequest()
        XCTAssertEqual(batched.host, "api.zerobounce.net")
        XCTAssertEqual(batched.path, "/v2/validatebatch")
        XCTAssertTrue(batched.body.contains("null"))
        XCTAssertTrue(batched.body.contains("203.0.113.9"))
    }

    func testOfflineErrorsAndSeparateClients() {
        let html = ZeroBounceSDK()
        html.initialize(apiKey: "html-403-user")
        let denied = expectation(description: "403")
        html.getCredits { result in
            if case .Failure(let error) = result {
                let text = self.shortMessage(error)
                XCTAssertTrue(text.contains("Access denied"), text)
            } else { XCTFail("html succeeded") }
            denied.fulfill()
        }
        wait(for: [denied], timeout: 5)

        let page = ZeroBounceSDK()
        page.initialize(apiKey: "html-200-user")
        let html200 = expectation(description: "200")
        page.validate(email: "a@example.com", ipAddress: "") { result in
            if case .Failure(let error) = result {
                XCTAssertTrue(self.shortMessage(error).contains("Access denied"))
            } else { XCTFail("html 200 succeeded") }
            html200.fulfill()
        }
        wait(for: [html200], timeout: 5)

        let empty = ZeroBounceSDK()
        empty.initialize(apiKey: "empty-user")
        let emptyExp = expectation(description: "empty")
        empty.validate(email: "a@example.com", ipAddress: "") { result in
            if case .Failure(let error) = result {
                XCTAssertTrue(self.shortMessage(error).contains("Empty response"))
            } else { XCTFail("empty succeeded") }
            emptyExp.fulfill()
        }
        wait(for: [emptyExp], timeout: 5)

        let bad = ZeroBounceSDK()
        bad.initialize(apiKey: "malformed-user")
        let badExp = expectation(description: "malformed")
        bad.validate(email: "a@example.com", ipAddress: "") { result in
            if case .Failure(let error) = result {
                let text = self.shortMessage(error)
                XCTAssertTrue(text.contains("not valid JSON"), text)
                XCTAssertNil(text.range(of: "<<<not-json>>>"))
            } else { XCTFail("malformed succeeded") }
            badExp.fulfill()
        }
        wait(for: [badExp], timeout: 5)

        let doubled = ZeroBounceSDK()
        doubled.initialize(apiKey: "double-error-user")
        let doubleExp = expectation(description: "double")
        doubled.getActivityData(email: "a@example.com") { result in
            if case .Failure(let error) = result {
                let text = self.shortMessage(error)
                XCTAssertTrue(text.contains("api_key is invalid"), text)
            } else { XCTFail("double succeeded") }
            doubleExp.fulfill()
        }
        wait(for: [doubleExp], timeout: 5)

        let cloud = ZeroBounceSDK()
        cloud.initialize(apiKey: "cf-json-user")
        let cloudExp = expectation(description: "cf")
        cloud.getCredits { result in
            if case .Failure(let error) = result {
                let text = self.shortMessage(error)
                XCTAssertNil(text.range(of: "developers.cloudflare.com"))
                XCTAssertTrue(text.contains("Access denied"), text)
            } else { XCTFail("cloudflare succeeded") }
            cloudExp.fulfill()
        }
        wait(for: [cloudExp], timeout: 5)

        let account = ZeroBounceSDK()
        account.initialize(apiKey: "batch-account-user")
        let accountExp = expectation(description: "account")
        account.validateBatch(emails: [["email_address": "a@example.com", "ip_address": ""]]) { result in
            if case .Failure(let error) = result {
                let text = self.shortMessage(error)
                XCTAssertTrue(text.contains("Invalid API Key"))
                XCTAssertTrue(text.contains("ran out of credits"))
            } else { XCTFail("account error succeeded") }
            accountExp.fulfill()
        }
        wait(for: [accountExp], timeout: 5)

        let partial = ZeroBounceSDK()
        partial.initialize(apiKey: "batch-partial-user")
        let partialExp = expectation(description: "partial")
        partial.validateBatch(emails: [
            ["email_address": "good@example.com", "ip_address": ""],
            ["email_address": "bad@", "ip_address": ""]
        ]) { result in
            if case .Success(let response) = result {
                XCTAssertEqual(response.emailBatch.first?.address, "good@example.com")
                XCTAssertEqual(response.errors.first?.emailAddress, "bad@")
            } else { XCTFail("partial failed") }
            partialExp.fulfill()
        }
        wait(for: [partialExp], timeout: 5)

        let missing = ZeroBounceSDK()
        missing.initialize(apiKey: "")
        OfflineURLProtocol.records = []
        let missingExp = expectation(description: "missing")
        missing.getCredits { result in
            if case .Failure(let error) = result {
                XCTAssertTrue(self.shortMessage(error).contains("not initialized"))
            } else { XCTFail("empty key succeeded") }
            missingExp.fulfill()
        }
        wait(for: [missingExp], timeout: 5)
        XCTAssertEqual(OfflineURLProtocol.records.count, 0)
    }

    func testOfflineFinderFileAndConcurrency() {
        let sdk = ZeroBounceSDK()
        sdk.initialize(apiKey: "file-key")
        var finder = ZBEmailFinderSendFileOptions()
        finder.hasHeaderRow = false
        finder.firstNameColumn = 2
        let finderExp = expectation(description: "finder file")
        let csv = FileManager.default.temporaryDirectory.appendingPathComponent("offline.csv")
        try? Data("domain\nexample.com\n".utf8).write(to: csv)
        sdk.sendEmailFinderFile(filePath: csv.path, domainColumn: 1, options: finder) { _ in
            finderExp.fulfill()
        }
        wait(for: [finderExp], timeout: 5)
        let sent = onlyRequest()
        XCTAssertEqual(sent.path, "/email-finder/sendfile")
        XCTAssertEqual(sent.host, "bulkapi.zerobounce.net")
        XCTAssertTrue(sent.body.contains("has_header_row"))
        XCTAssertTrue(sent.body.contains("false"))

        let group = DispatchGroup()
        let concurrent = NSLock()
        var echoes: [Int: String] = [:]
        for index in 0..<8 {
            group.enter()
            DispatchQueue.global().async {
                let client = ZeroBounceSDK()
                client.initialize(apiKey: "conc-\(index)")
                client.validate(email: "person@example.com", ipAddress: "") { result in
                    if case .Success(let response) = result {
                        concurrent.lock()
                        echoes[index] = response.address
                        concurrent.unlock()
                    }
                    group.leave()
                }
            }
        }
        XCTAssertEqual(group.wait(timeout: .now() + 8), .success)
        let keys = OfflineURLProtocol.records.filter { $0.apiKey.hasPrefix("conc-") }
        XCTAssertEqual(keys.count, 8)
        for index in 0..<8 {
            XCTAssertEqual(echoes[index], "conc-\(index)")
        }
    }


    // MARK: Validate options, S3 / SFTP bulk, Inbox Placement Tester
    //
    // Ported from the Python SDK (407f0a8 and b0444f8). Every request is
    // answered by OfflineURLProtocol; nothing here reaches the live API.

    /// Runs one SDK call and returns the single request it sent.
    private func send(_ block: (@escaping () -> ()) -> ()) -> OfflineRecord {
        OfflineURLProtocol.records = []
        let done = expectation(description: "request finished")
        block { done.fulfill() }
        wait(for: [done], timeout: 5)
        return onlyRequest()
    }

    /// Runs one SDK call that must be rejected before any request is sent.
    private func expectRejected(
        _ fragment: String,
        file: StaticString = #file,
        line: UInt = #line,
        _ block: (@escaping (String?) -> ()) -> ()
    ) {
        OfflineURLProtocol.records = []
        var message: String?
        let done = expectation(description: "rejected: \(fragment)")
        block { text in
            message = text
            done.fulfill()
        }
        wait(for: [done], timeout: 5)
        XCTAssertNotNil(message, "expected a failure mentioning \(fragment)", file: file, line: line)
        XCTAssertTrue(message?.contains(fragment) == true, message ?? "", file: file, line: line)
        XCTAssertEqual(OfflineURLProtocol.records.count, 0, "no request should have been sent", file: file, line: line)
    }

    private func failureText<T>(_ result: ZeroBounceSDK.ZBResult<T>) -> String? {
        if case .Failure(let error) = result { return "\(error)" }
        return nil
    }

    private func dictFailureText(_ result: ZeroBounceSDK.ZBDictionaryResult) -> String? {
        if case .Failure(let error) = result { return "\(error)" }
        return nil
    }

    /// Splits a form-encoded request body into its decoded fields.
    private func formFields(_ record: OfflineRecord) -> [String: String] {
        var fields: [String: String] = [:]
        for pair in record.body.split(separator: "&") {
            let parts = pair.split(separator: "=", maxSplits: 1, omittingEmptySubsequences: false)
            guard parts.count == 2 else { continue }
            let name = String(parts[0]).removingPercentEncoding ?? String(parts[0])
            fields[name] = String(parts[1]).removingPercentEncoding ?? String(parts[1])
        }
        return fields
    }

    /// The plain (non-file) fields of a multipart/form-data request body.
    private func multipartFields(_ record: OfflineRecord) -> [String: String] {
        var fields: [String: String] = [:]
        let marker = "Content-Disposition: form-data; name=\""
        var rest = Substring(record.body)
        while let start = rest.range(of: marker) {
            rest = rest[start.upperBound...]
            guard let quote = rest.range(of: "\"") else { break }
            let name = String(rest[..<quote.lowerBound])
            let after = rest[quote.upperBound...]
            // A file part goes on with `; filename=...`; a plain field ends
            // its headers right after the name. Swift reads "\r\n" as one
            // Character, so the separators are searched for, not scanned.
            guard after.hasPrefix("\r\n\r\n"),
                  let blank = after.range(of: "\r\n\r\n"),
                  let end = after[blank.upperBound...].range(of: "\r\n") else { continue }
            fields[name] = String(after[blank.upperBound..<end.lowerBound])
        }
        return fields
    }

    /// `remove_duplicate` (API default true; a 400 when more than half the
    /// rows would be dropped) is sent on all four sendfile entry points only
    /// when the caller sets it, as "true" or "false".
    func testOfflineSendFileSendsRemoveDuplicateOnlyWhenSet() {
        let sdk = ZeroBounceSDK()
        sdk.initialize(apiKey: "file-key")
        let csv = FileManager.default.temporaryDirectory.appendingPathComponent("remove-duplicate.csv")
        try? Data("email\nperson@example.com\n".utf8).write(to: csv)
        let data = Data("email\nperson@example.com\n".utf8)

        typealias Call = (Bool?, @escaping () -> ()) -> ()
        let calls: [(String, String, Call)] = [
            ("sendFile(filePath:)", "/v2/sendfile", { flag, finish in
                sdk.sendFile(filePath: csv.path, emailAddressColumn: 1, hasHeaderRow: true,
                             removeDuplicate: flag) { _ in finish() }
            }),
            ("sendFile(fileData:)", "/v2/sendfile", { flag, finish in
                sdk.sendFile(fileData: data, fileName: "list.csv", emailAddressColumn: 1, hasHeaderRow: true,
                             removeDuplicate: flag) { _ in finish() }
            }),
            ("scoringSendFile(filePath:)", "/v2/scoring/sendfile", { flag, finish in
                sdk.scoringSendFile(filePath: csv.path, emailAddressColumn: 1, hasHeaderRow: true,
                                    removeDuplicate: flag) { _ in finish() }
            }),
            ("scoringSendFile(fileData:)", "/v2/scoring/sendfile", { flag, finish in
                sdk.scoringSendFile(fileData: data, fileName: "list.csv", emailAddressColumn: 1, hasHeaderRow: true,
                                    removeDuplicate: flag) { _ in finish() }
            }),
        ]
        for (name, path, call) in calls {
            for flag in [true, false, nil] as [Bool?] {
                let sent = send { finish in call(flag, finish) }
                XCTAssertEqual(sent.path, path, name)
                let fields = multipartFields(sent)
                XCTAssertEqual(fields["api_key"], "file-key", name)
                XCTAssertEqual(fields["email_address_column"], "1", name)
                XCTAssertEqual(fields["has_header_row"], "true", name)
                XCTAssertEqual(fields["remove_duplicate"], flag.map { $0 ? "true" : "false" },
                               "\(name) remove_duplicate=\(String(describing: flag))")
                // The bulk root's S3/SFTP spelling is not the sendfile one.
                XCTAssertNil(fields["remove_duplicates"], name)
            }
        }
    }

    /// Runs one SDK call and returns the error message it failed with.
    private func failureMessage(_ block: (@escaping (String?) -> ()) -> ()) -> String {
        var message: String?
        let done = expectation(description: "failed")
        block { text in
            message = text
            done.fulfill()
        }
        wait(for: [done], timeout: 5)
        XCTAssertNotNil(message, "expected a failure")
        return message ?? ""
    }

    /// An invalid or drained key answers with an HTTP 200 and an error-only
    /// body. Every call must fail with the API's own message.
    func testOfflineADeadKeyIsAFailureOnEveryCall() {
        let sdk = ZeroBounceSDK()
        sdk.initialize(apiKey: "dead-key-user")
        let drained = "Invalid API key or your account ran out of credits"
        func dictText(_ result: ZeroBounceSDK.ZBDictionaryResult) -> String? {
            if case .Failure(let error) = result { return shortMessage(error) }
            return nil
        }
        func jsonText(_ result: ZeroBounceSDK.ZBJsonResult) -> String? {
            if case .Failure(let error) = result { return shortMessage(error) }
            return nil
        }
        func typedText<T>(_ result: ZeroBounceSDK.ZBResult<T>) -> String? {
            if case .Failure(let error) = result { return shortMessage(error) }
            return nil
        }
        let calls: [(String, String, (@escaping (String?) -> ()) -> ())] = [
            ("validate", drained, { report in sdk.validate(email: "a@example.com") { report(typedText($0)) } }),
            ("activity", drained, { report in sdk.getActivityData(email: "a@example.com") { report(typedText($0)) } }),
            ("apiUsage", "Invalid API key", { report in
                sdk.getApiUsage(startDate: Date(timeIntervalSince1970: 0), endDate: Date(timeIntervalSince1970: 86_400)) { report(typedText($0)) }
            }),
            ("findEmail", drained, { report in sdk.findEmail(domain: "example.com", firstName: "john") { report(typedText($0)) } }),
            ("findDomain", drained, { report in sdk.findDomain(domain: "example.com") { report(typedText($0)) } }),
            ("addFilter", drained, { report in sdk.addFilter(rule: "allow", target: "email", value: "x@example.com") { report(dictText($0)) } }),
            ("deleteFilter", drained, { report in sdk.deleteFilter(rule: "allow", target: "email", value: "x@example.com") { report(dictText($0)) } }),
            ("listFilters", drained, { report in sdk.listFilters { report(jsonText($0)) } }),
            ("listFilters POST", drained, { report in sdk.listFilters(usePost: true) { report(jsonText($0)) } }),
        ]
        for (name, expected, call) in calls {
            let message = failureMessage(call)
            XCTAssertTrue(message.contains(expected), "\(name): \(message)")
            XCTAssertFalse(message.contains("{"), "\(name) carries raw JSON: \(message)")
        }
    }

    func testOfflineAFilterMessageIsStillAResult() {
        let sdk = ZeroBounceSDK()
        sdk.initialize(apiKey: "filter-message-user")
        var added: [String: Any]?
        let done = expectation(description: "added")
        sdk.addFilter(rule: "allow", target: "email", value: "x@example.com") { result in
            if case .Success(let dict) = result { added = dict }
            done.fulfill()
        }
        wait(for: [done], timeout: 5)
        XCTAssertEqual(added?["Message"] as? String, "Filter has been added.")
    }

    /// LIVE (2026-11-11): the finder answers a search it could not resolve
    /// with email_confidence "undetermined", which the enum did not have, so
    /// the whole response failed to decode. The docs spell the values in
    /// capitals (HIGH, MEDIUM, LOW); a value the SDK does not know yet must
    /// not fail the response either.
    func testOfflineEmailConfidenceDecodesEveryValueTheApiSends() throws {
        func finder(_ confidence: String) throws -> ZBEmailFinderResponse {
            let json = #"{"email":"","email_confidence":"\#(confidence)","domain":"example.com","company_name":"","did_you_mean":"","failure_reason":""}"#
            return try JSONDecoder().decode(ZBEmailFinderResponse.self, from: Data(json.utf8))
        }
        XCTAssertEqual(try finder("undetermined").emailConfidence, .undetermined)
        XCTAssertEqual(try finder("high").emailConfidence, .high)
        XCTAssertEqual(try finder("HIGH").emailConfidence, .high)
        XCTAssertEqual(try finder("Medium").emailConfidence, .medium)
        XCTAssertEqual(try finder("").emailConfidence, .none)
        XCTAssertEqual(try finder("something-new").emailConfidence, .unknown)

        func domain(_ confidence: String) throws -> ZBDomainSearchResponse {
            let json = #"{"domain":"example.com","company_name":"","format":"unknown","confidence":"\#(confidence)","did_you_mean":"","failure_reason":"","other_domain_formats":[]}"#
            return try JSONDecoder().decode(ZBDomainSearchResponse.self, from: Data(json.utf8))
        }
        XCTAssertEqual(try domain("undetermined").confidence, .undetermined)
        XCTAssertEqual(try domain("LOW").confidence, .low)
        XCTAssertEqual(try domain("something-new").confidence, .unknown)
    }

    func testOfflineValidateSendsTheNewOptionsOnlyWhenSet() {
        let sdk = ZeroBounceSDK()
        sdk.initialize(apiKey: "validate-key")

        let plain = send { finish in
            sdk.validate(email: "a@example.com", ipAddress: "", options: ZBValidateOptions()) { _ in finish() }
        }
        for absent in ["domain_info", "await", "greylist_processing", "callback_url"] {
            XCTAssertFalse(plain.query.contains("\(absent)="), "\(absent) should not be sent: \(plain.query)")
        }

        let full = send { finish in
            sdk.validate(
                email: "a@example.com",
                ipAddress: "",
                options: ZBValidateOptions(
                    domainInfo: true,
                    greylistProcessing: true,
                    callbackUrl: "https://example.com/greylist",
                    awaitDomainInfo: true
                )
            ) { _ in finish() }
        }
        // Booleans go on the wire as the strings "true"/"false".
        XCTAssertTrue(full.query.contains("domain_info=true"), full.query)
        XCTAssertTrue(full.query.contains("await=true"), full.query)
        XCTAssertTrue(full.query.contains("greylist_processing=true"), full.query)
        XCTAssertTrue(full.query.contains("callback_url="), full.query)

        let posted = send { finish in
            sdk.validate(
                email: "a@example.com",
                ipAddress: "",
                options: ZBValidateOptions(
                    domainInfo: false,
                    greylistProcessing: true,
                    callbackUrl: "https://example.com/greylist",
                    usePost: true,
                    awaitDomainInfo: false
                )
            ) { _ in finish() }
        }
        XCTAssertEqual(posted.method, "POST")
        XCTAssertTrue(posted.body.contains("domain_info=false"), posted.body)
        XCTAssertTrue(posted.body.contains("await=false"), posted.body)
        XCTAssertTrue(posted.body.contains("callback_url="), posted.body)

        let postedPlain = send { finish in
            sdk.validate(email: "a@example.com", ipAddress: "", options: ZBValidateOptions(usePost: true)) { _ in finish() }
        }
        XCTAssertEqual(postedPlain.method, "POST")
        XCTAssertFalse(postedPlain.body.contains("await="), postedPlain.body)

        let getFalse = send { finish in
            sdk.validate(
                email: "a@example.com", ipAddress: "",
                options: ZBValidateOptions(domainInfo: true, awaitDomainInfo: false)
            ) { _ in finish() }
        }
        XCTAssertTrue(getFalse.query.contains("await=false"), getFalse.query)
        let postTrue = send { finish in
            sdk.validate(
                email: "a@example.com", ipAddress: "",
                options: ZBValidateOptions(domainInfo: true, usePost: true, awaitDomainInfo: true)
            ) { _ in finish() }
        }
        XCTAssertTrue(postTrue.body.contains("await=true"), postTrue.body)

        // validatebatch never carries it, in the query or the body.
        let batch = send { finish in
            sdk.validateBatch(
                emails: [["email_address": "a@example.com", "ip_address": ""]],
                options: ZBValidateOptions(domainInfo: true, awaitDomainInfo: true)
            ) { _ in finish() }
        }
        XCTAssertFalse(batch.query.contains("await"), batch.query)
        XCTAssertFalse(batch.body.contains("await"), batch.body)
    }

    func testOfflineValidateDecodesDomainDetectedServices() throws {
        let decoder = JSONDecoder()
        func decode(_ extra: String) throws -> ZBValidateResponse {
            try decoder.decode(ZBValidateResponse.self, from: Data(
                (#"{"address":"a@example.com","status":"valid"# + "\"" + extra + "}").utf8))
        }
        let full = try decode(#","domain_detected_services":{"integrations":[{"name":"Stripe","key":"stripe","category":"Developer & Cloud"}],"services":[{"name":"Zendesk","key":"zendesk","category":"Email & Messaging"},{"name":"Miro","key":"miro","category":"Productivity & Collaboration"}]}"#)
        XCTAssertEqual(full.domainDetectedServices?.integrations,
                       [ZBDetectedService(name: "Stripe", key: "stripe", category: "Developer & Cloud")])
        XCTAssertEqual(full.domainDetectedServices?.services.count, 2)
        XCTAssertEqual(full.domainDetectedServices?.services.first?.key, "zendesk")

        let empty = try decode(#","domain_detected_services":{"integrations":[],"services":[]}"#)
        XCTAssertEqual(empty.domainDetectedServices, ZBDomainDetectedServices())
        XCTAssertNil(try decode(#","domain_detected_services":null"#).domainDetectedServices)
        XCTAssertNil(try decode("").domainDetectedServices)

        for bad in [#"5"#, #""x""#, #"[]"#, #"{"integrations":"x"}"#, #"{"services":[null]}"#,
                    #"{"services":[{"name":5}]}"#, #"{"integrations":[{"key":true}]}"#] {
            XCTAssertThrowsError(try decode(#","domain_detected_services":"# + bad), bad)
        }
        // A batch row shares the model.
        let batch = try decoder.decode(ZBValidateBatchResponse.self, from: Data(
            #"{"email_batch":[{"address":"a@example.com","status":"valid","domain_detected_services":{"integrations":[],"services":[{"name":"Loom","key":"loom","category":"Productivity & Collaboration"}]}}],"errors":[]}"#.utf8))
        XCTAssertEqual(batch.emailBatch.first?.domainDetectedServices?.services.first?.name, "Loom")
        // Round trip through Codable keeps it.
        let again = try decoder.decode(ZBValidateResponse.self, from: JSONEncoder().encode(full))
        XCTAssertEqual(again, full)
    }

    func testOfflineGreylistMessageDecodesWithoutProcessedAt() {
        // While a greylist retry is still running the API answers with
        // "Message" and no processed_at.
        let json = Data(#"""
        {"address":"a@example.com","Message":"Greylisted email, we will retry",
         "domain_website_exists":"true","domain_registrant_company_name":"Example Inc"}
        """#.utf8)

        let response = try? JSONDecoder().decode(ZBValidateResponse.self, from: json)

        XCTAssertEqual(response?.message, "Greylisted email, we will retry")
        XCTAssertEqual(response?.domainWebsiteExists, "true")
        XCTAssertEqual(response?.domainRegistrantCompanyName, "Example Inc")
        XCTAssertNil(response?.processedAt)
    }

    func testOfflineCallbackUrlWithoutGreylistProcessingSendsNoRequest() {
        let sdk = ZeroBounceSDK()
        sdk.initialize(apiKey: "validate-key")

        expectRejected("greylist_processing") { report in
            sdk.validate(
                email: "a@example.com", ipAddress: "",
                options: ZBValidateOptions(callbackUrl: "https://example.com/cb")
            ) { report(self.failureText($0)) }
        }
        expectRejected("greylist_processing") { report in
            sdk.validate(
                email: "a@example.com", ipAddress: "",
                options: ZBValidateOptions(greylistProcessing: false, callbackUrl: "https://example.com/cb")
            ) { report(self.failureText($0)) }
        }
        expectRejected("callback_url") { report in
            sdk.validate(
                email: "a@example.com", ipAddress: "",
                options: ZBValidateOptions(greylistProcessing: true, callbackUrl: "   ")
            ) { report(self.failureText($0)) }
        }
    }

    func testOfflineS3AndSftpFileJobsSendTheDocumentedFieldsOnly() {
        let sdk = ZeroBounceSDK()
        sdk.initialize(apiKey: "bulk-key")

        let finder = send { finish in
            sdk.emailFinderS3File(
                options: ZBBulkFileJobOptions(
                    fileName: "lists/leads.csv",
                    returnUrl: "https://example.com/done"
                )
            ) { _ in finish() }
        }
        XCTAssertEqual(finder.method, "POST")
        XCTAssertEqual(finder.host, "bulkapi.zerobounce.net")
        // The S3 and SFTP jobs live on the bulkapi root, WITHOUT /v2.
        XCTAssertEqual(finder.path, "/emailFinderS3file")
        XCTAssertTrue(finder.body.contains("file_name=lists/leads.csv")
            || finder.body.contains("file_name=lists%2Fleads.csv"), finder.body)
        XCTAssertTrue(finder.body.contains("return_url="), finder.body)
        XCTAssertTrue(finder.body.contains("has_header_row=true"), finder.body)
        // Options that were never set stay off the request entirely.
        XCTAssertFalse(finder.body.contains("remove_duplicates"), finder.body)

        let domains = send { finish in
            sdk.domainSearchS3File(
                options: ZBBulkFileJobOptions(
                    fileName: "lists/leads.csv",
                    hasHeaderRow: false,
                    removeDuplicates: true,
                    returnUrl: "https://example.com/done"
                )
            ) { _ in finish() }
        }
        XCTAssertEqual(domains.path, "/domainSearchS3file")
        XCTAssertTrue(domains.body.contains("has_header_row=false"), domains.body)
        XCTAssertTrue(domains.body.contains("remove_duplicates=true"), domains.body)
        XCTAssertTrue(domains.body.contains("return_url="), domains.body)

        // LIVE: the docs call file_name optional for validateSFTPfile, but the
        // API answers "Empty parameter: file_name" without it, and every job
        // needs a return_url as well.
        let named = ZBBulkFileJobOptions(
            fileName: "my_file.txt",
            returnUrl: "https://example.com/done"
        )
        let sftp = send { finish in
            sdk.validateSFTPFile(options: named) { _ in finish() }
        }
        XCTAssertEqual(sftp.path, "/validateSFTPfile")
        XCTAssertTrue(sftp.body.contains("file_name=my_file.txt"), sftp.body)
        XCTAssertTrue(sftp.body.contains("return_url="), sftp.body)

        XCTAssertEqual(send { finish in sdk.scoreSFTPFile(options: named) { _ in finish() } }.path, "/scoreSFTPfile")
        XCTAssertEqual(send { finish in sdk.emailFinderSFTPFile(options: named) { _ in finish() } }.path, "/emailFinderSFTPfile")
        XCTAssertEqual(send { finish in sdk.domainSearchSFTPFile(options: named) { _ in finish() } }.path, "/domainSearchSFTPfile")

        // exportSFTPfile takes export_path, not the export_bucket exportS3file uses.
        let exported = send { finish in
            sdk.exportSFTPFile(fileId: "fid", exportPath: "/exports") { _ in finish() }
        }
        XCTAssertEqual(exported.path, "/exportSFTPfile")
        XCTAssertTrue(exported.body.contains("file_id=fid"), exported.body)
        XCTAssertTrue(exported.body.contains("export_path="), exported.body)
        XCTAssertFalse(exported.body.contains("export_bucket"), exported.body)

        let exportedDefault = send { finish in
            sdk.exportSFTPFile(fileId: "fid", exportPath: nil) { _ in finish() }
        }
        XCTAssertFalse(exportedDefault.body.contains("export_path"), exportedDefault.body)
    }

    func testOfflineBulkJobsRejectInvalidArgumentsBeforeARequest() {
        let sdk = ZeroBounceSDK()
        sdk.initialize(apiKey: "bulk-key")
        let blank = ZBBulkFileJobOptions(fileName: "   ")

        expectRejected("file_name") { report in
            sdk.emailFinderS3File(options: ZBBulkFileJobOptions()) { report(self.failureText($0)) }
        }
        expectRejected("file_name") { report in
            sdk.domainSearchS3File(options: blank) { report(self.failureText($0)) }
        }
        expectRejected("file_name") { report in
            sdk.scoreSFTPFile(options: blank) { report(self.failureText($0)) }
        }
        expectRejected("file_name") { report in
            sdk.emailFinderSFTPFile(options: blank) { report(self.failureText($0)) }
        }
        expectRejected("file_name") { report in
            sdk.domainSearchSFTPFile(options: blank) { report(self.failureText($0)) }
        }
        // A blank name is rejected just like a missing one, here too.
        expectRejected("file_name") { report in
            sdk.validateSFTPFile(options: blank) { report(self.failureText($0)) }
        }
        expectRejected("file_name") { report in
            sdk.validateSFTPFile(options: ZBBulkFileJobOptions()) { report(self.failureText($0)) }
        }
        // LIVE: return_url is required on every one of these jobs as well.
        expectRejected("return_url") { report in
            sdk.validateSFTPFile(options: ZBBulkFileJobOptions(fileName: "my_file.txt")) {
                report(self.failureText($0))
            }
        }
        expectRejected("return_url") { report in
            sdk.emailFinderS3File(options: ZBBulkFileJobOptions(fileName: "f.csv")) {
                report(self.failureText($0))
            }
        }
        expectRejected("file_id") { report in
            sdk.sendEvaluatedFile(fileId: "  ") { report(self.failureText($0)) }
        }
        expectRejected("file_id") { report in
            sdk.exportSFTPFile(fileId: "  ", exportPath: nil) { report(self.failureText($0)) }
        }
        expectRejected("export_path") { report in
            sdk.exportSFTPFile(fileId: "fid", exportPath: " ") { report(self.failureText($0)) }
        }
    }

    func testOfflineS3ValidateAndScoreCarryAReturnUrlAndNothingUndocumented() {
        let sdk = ZeroBounceSDK()
        sdk.initialize(apiKey: "s3-key")

        var validate = ZBValidateS3FileOptions(
            fileName: "bucket/key.csv",
            returnUrl: "https://example.com/done"
        )
        validate.hasHeaderRow = true
        validate.removeDuplicates = true
        validate.emailAddressColumn = 1
        validate.firstNameColumn = 2
        validate.lastNameColumn = 3
        validate.genderColumn = 4
        validate.ipAddressColumn = 5
        validate.allowPhase2 = false

        let sent = send { finish in sdk.validateS3File(options: validate) { _ in finish() } }
        XCTAssertEqual(sent.method, "POST")
        XCTAssertEqual(sent.host, "bulkapi.zerobounce.net")
        // The S3 jobs live on the bulkapi root, WITHOUT /v2.
        XCTAssertEqual(sent.path, "/validateS3file")
        // The key travels in the form body here, not on the query string.
        XCTAssertEqual(sent.apiKey, "s3-key")
        XCTAssertFalse(sent.query.contains("api_key="), sent.query)

        let fields = formFields(sent)
        XCTAssertEqual(fields["api_key"], "s3-key")
        XCTAssertEqual(fields["file_name"], "bucket/key.csv")
        // LIVE: without this the API answers HTTP 400 "Provided return URL is
        // not permitted: None", so it is always sent.
        XCTAssertEqual(fields["return_url"], "https://example.com/done")
        XCTAssertEqual(fields["has_header_row"], "true")
        XCTAssertEqual(fields["remove_duplicates"], "true")
        XCTAssertEqual(fields["email_address_column"], "1")
        XCTAssertEqual(fields["first_name_column"], "2")
        XCTAssertEqual(fields["last_name_column"], "3")
        XCTAssertEqual(fields["gender_column"], "4")
        XCTAssertEqual(fields["ip_address_column"], "5")
        XCTAssertEqual(fields["allow_phase_2"], "false")
        // The undocumented singular spelling is no longer sent beside it.
        XCTAssertNil(fields["remove_duplicate"])

        var score = ZBScoreS3FileOptions(
            fileName: "bucket/key.csv",
            returnUrl: "https://example.com/done"
        )
        score.hasHeaderRow = false
        score.emailAddressColumn = 2

        let scored = send { finish in sdk.scoreS3File(options: score) { _ in finish() } }
        XCTAssertEqual(scored.method, "POST")
        XCTAssertEqual(scored.path, "/scoreS3file")
        let scoreFields = formFields(scored)
        XCTAssertEqual(scoreFields["file_name"], "bucket/key.csv")
        XCTAssertEqual(scoreFields["return_url"], "https://example.com/done")
        XCTAssertEqual(scoreFields["has_header_row"], "false")
        XCTAssertEqual(scoreFields["email_address_column"], "2")
        XCTAssertNil(scoreFields["remove_duplicate"])
        // Unset options stay off the request entirely.
        XCTAssertNil(scoreFields["remove_duplicates"])

        // A blank value is rejected the same way a missing one would be, and
        // the type system takes care of a missing one.
        expectRejected("file_name") { report in
            sdk.validateS3File(options: ZBValidateS3FileOptions(fileName: " ", returnUrl: "https://e.test/d")) {
                report(self.failureText($0))
            }
        }
        expectRejected("return_url") { report in
            sdk.validateS3File(options: ZBValidateS3FileOptions(fileName: "f.csv", returnUrl: "  ")) {
                report(self.failureText($0))
            }
        }
        expectRejected("file_name") { report in
            sdk.scoreS3File(options: ZBScoreS3FileOptions(fileName: "", returnUrl: "https://e.test/d")) {
                report(self.failureText($0))
            }
        }
        expectRejected("return_url") { report in
            sdk.scoreS3File(options: ZBScoreS3FileOptions(fileName: "f.csv", returnUrl: "")) {
                report(self.failureText($0))
            }
        }
    }

    func testOfflineS3JobsParseTheirResponses() {
        let ok = ZeroBounceSDK()
        ok.initialize(apiKey: "s3-ok")
        var response: ZBSendFileResponse?
        let done = expectation(description: "parsed")
        ok.scoreS3File(options: ZBScoreS3FileOptions(fileName: "f.csv", returnUrl: "https://e.test/d")) { result in
            if case .Success(let value) = result { response = value }
            done.fulfill()
        }
        wait(for: [done], timeout: 5)
        XCTAssertEqual(response?.fileId, "s3-ok")
        XCTAssertEqual(response?.success, true)

        // An HTTP 200 carrying "success": false is a failure, here too.
        let failing = ZeroBounceSDK()
        failing.initialize(apiKey: "success-false-s3")
        let message = failureMessage { report in
            failing.validateS3File(options: ZBValidateS3FileOptions(fileName: "f.csv", returnUrl: "https://e.test/d")) {
                report(self.failureText($0))
            }
        }
        XCTAssertTrue(message.contains("File cannot be found."), message)

        // And an access-denied HTML page stays a short message.
        let blocked = ZeroBounceSDK()
        blocked.initialize(apiKey: "html-403-s3")
        var short = ""
        let denied = expectation(description: "denied")
        blocked.exportS3File(fileId: "fid", exportBucket: nil) { result in
            if case .Failure(let error) = result { short = self.shortMessage(error) }
            denied.fulfill()
        }
        wait(for: [denied], timeout: 5)
        XCTAssertFalse(short.isEmpty, short)
    }

    func testOfflineExportS3FileCanLeaveTheBucketToTheAccountSettings() {
        let sdk = ZeroBounceSDK()
        sdk.initialize(apiKey: "export-key")

        let named = send { finish in
            sdk.exportS3File(fileId: "fid", exportBucket: "my-bucket") { _ in finish() }
        }
        XCTAssertEqual(named.method, "POST")
        XCTAssertEqual(named.path, "/exportS3file")
        XCTAssertEqual(formFields(named)["file_id"], "fid")
        // exportS3file takes export_bucket, not the export_path exportSFTPfile uses.
        XCTAssertEqual(formFields(named)["export_bucket"], "my-bucket")
        XCTAssertNil(formFields(named)["export_path"])

        // export_bucket is optional: without one the account's settings decide.
        let defaulted = send { finish in
            sdk.exportS3File(fileId: "fid", exportBucket: nil) { _ in finish() }
        }
        XCTAssertNil(formFields(defaulted)["export_bucket"])
        XCTAssertEqual(formFields(defaulted)["file_id"], "fid")

        expectRejected("file_id") { report in
            sdk.exportS3File(fileId: "  ", exportBucket: nil) { report(self.failureText($0)) }
        }
        // A blank bucket is a mistake rather than "use the default".
        expectRejected("export_bucket") { report in
            sdk.exportS3File(fileId: "fid", exportBucket: " ") { report(self.failureText($0)) }
        }
    }

    func testOfflineEmailFinderFileNeedsAFirstNameOrFullNameColumn() {
        let sdk = ZeroBounceSDK()
        sdk.initialize(apiKey: "finder-key")
        let csv = FileManager.default.temporaryDirectory.appendingPathComponent("finder-columns.csv")
        try? Data("domain,first,full\nexample.com,Jane,Jane Doe\n".utf8).write(to: csv)

        var full = ZBEmailFinderSendFileOptions()
        full.fullNameColumn = 3
        let sent = send { finish in
            sdk.sendEmailFinderFile(filePath: csv.path, domainColumn: 1, options: full) { _ in finish() }
        }
        XCTAssertEqual(sent.method, "POST")
        XCTAssertEqual(sent.host, "bulkapi.zerobounce.net")
        XCTAssertEqual(sent.path, "/email-finder/sendfile")
        XCTAssertEqual(sent.apiKey, "finder-key")
        XCTAssertTrue(sent.body.contains("full_name_column"), sent.body)

        var first = ZBEmailFinderSendFileOptions()
        first.firstNameColumn = 2
        let data = send { finish in
            sdk.sendEmailFinderFileData(
                fileData: Data("domain,first\nexample.com,Jane\n".utf8),
                fileName: "finder.csv",
                domainColumn: 1,
                options: first
            ) { _ in finish() }
        }
        XCTAssertEqual(data.path, "/email-finder/sendfile")
        XCTAssertTrue(data.body.contains("first_name_column"), data.body)

        // Neither name column: the file has nothing to search with.
        expectRejected("first_name_column or full_name_column") { report in
            sdk.sendEmailFinderFile(filePath: csv.path, domainColumn: 1, options: nil) {
                report(self.failureText($0))
            }
        }
        expectRejected("first_name_column or full_name_column") { report in
            sdk.sendEmailFinderFile(
                filePath: csv.path,
                domainColumn: 1,
                options: ZBEmailFinderSendFileOptions()
            ) { report(self.failureText($0)) }
        }
        expectRejected("first_name_column or full_name_column") { report in
            sdk.sendEmailFinderFileData(
                fileData: Data("domain\nexample.com\n".utf8),
                fileName: "finder.csv",
                domainColumn: 1,
                options: ZBEmailFinderSendFileOptions()
            ) { report(self.failureText($0)) }
        }
        expectRejected("domain_column") { report in
            sdk.sendEmailFinderFile(filePath: csv.path, domainColumn: 0, options: full) {
                report(self.failureText($0))
            }
        }
    }

    func testOfflineFindEmailWorksWithoutAFirstName() {
        let sdk = ZeroBounceSDK()
        sdk.initialize(apiKey: "guess-key")

        // first_name is optional: a last name alone is a valid search.
        let byLastName = send { finish in
            sdk.findEmail(domain: "example.com", lastName: "Doe") { _ in finish() }
        }
        XCTAssertEqual(byLastName.method, "GET")
        XCTAssertEqual(byLastName.path, "/v2/guessformat")
        XCTAssertTrue(byLastName.query.contains("domain=example.com"), byLastName.query)
        XCTAssertTrue(byLastName.query.contains("last_name=Doe"), byLastName.query)
        XCTAssertFalse(byLastName.query.contains("first_name="), byLastName.query)
        XCTAssertTrue(byLastName.query.contains("api_key=guess-key"), byLastName.query)

        let byMiddleName = send { finish in
            sdk.findEmail(companyName: "Acme", middleName: "Q") { _ in finish() }
        }
        XCTAssertTrue(byMiddleName.query.contains("company_name=Acme"), byMiddleName.query)
        XCTAssertTrue(byMiddleName.query.contains("middle_name=Q"), byMiddleName.query)
        XCTAssertFalse(byMiddleName.query.contains("first_name="), byMiddleName.query)

        // A first name still goes out, and a blank one is left off.
        let full = send { finish in
            sdk.findEmail(domain: "example.com", firstName: "Jane", middleName: nil, lastName: "Doe") { _ in finish() }
        }
        XCTAssertTrue(full.query.contains("first_name=Jane"), full.query)
        XCTAssertFalse(full.query.contains("middle_name="), full.query)

        let blankFirst = send { finish in
            sdk.findEmail(domain: "example.com", firstName: "  ", lastName: "Doe") { _ in finish() }
        }
        XCTAssertFalse(blankFirst.query.contains("first_name="), blankFirst.query)

        // With no name at all /guessformat is the domain search, which
        // findDomain covers, so findEmail says so instead of sending it.
        expectRejected("first_name, middle_name or last_name") { report in
            sdk.findEmail(domain: "example.com") { report(self.failureText($0)) }
        }
        expectRejected("first_name, middle_name or last_name") { report in
            sdk.findEmail(companyName: "Acme") { report(self.failureText($0)) }
        }

        // Domain search is untouched: same endpoint, no name parameters.
        let domainOnly = send { finish in
            sdk.findDomain(domain: "example.com") { _ in finish() }
        }
        XCTAssertEqual(domainOnly.path, "/v2/guessformat")
        XCTAssertTrue(domainOnly.query.contains("domain=example.com"), domainOnly.query)
        XCTAssertFalse(domainOnly.query.contains("last_name="), domainOnly.query)
    }

    func testOfflineInboxPlacementTestTakesPerProviderSeatsAndChecksItsFields() {
        let sdk = ZeroBounceSDK()
        sdk.initialize(apiKey: "ipt-key")

        let created = send { finish in
            sdk.createInboxPlacementTest(
                name: "Launch",
                options: ZBCreateInboxPlacementTestOptions(
                    testType: 2,
                    providerIds: [3],
                    seedIds: [7],
                    providers: [
                        ZBInboxPlacementTestProvider(id: 1, maxSeeds: 5),
                        ZBInboxPlacementTestProvider(id: 2, maxSeeds: 10)
                    ]
                )
            ) { _ in finish() }
        }
        XCTAssertEqual(created.method, "POST")
        XCTAssertEqual(created.path, "/api/ipt/test")
        XCTAssertEqual(created.authHeader, "Bearer ipt-key")
        XCTAssertEqual(
            created.body,
            #"{"name":"Launch","providerIds":[3],"providers":[{"id":1,"maxSeeds":5},{"id":2,"maxSeeds":10}],"seedIds":[7],"testType":2}"#
        )

        // Not set, not sent.
        let bare = send { finish in
            sdk.createInboxPlacementTest(name: "Bare", options: nil) { _ in finish() }
        }
        XCTAssertEqual(bare.body, #"{"name":"Bare"}"#)

        expectRejected("name") { report in
            sdk.createInboxPlacementTest(name: String(repeating: "x", count: 65)) {
                report(self.dictFailureText($0))
            }
        }
        // 64 is the limit, not one less.
        let atTheLimit = send { finish in
            sdk.createInboxPlacementTest(name: String(repeating: "x", count: 64)) { _ in finish() }
        }
        XCTAssertEqual(atTheLimit.path, "/api/ipt/test")

        expectRejected("testType") { report in
            sdk.createInboxPlacementTest(
                name: "Launch",
                options: ZBCreateInboxPlacementTestOptions(testType: 4)
            ) { report(self.dictFailureText($0)) }
        }
        expectRejected("testType") { report in
            sdk.createInboxPlacementTest(
                name: "Launch",
                options: ZBCreateInboxPlacementTestOptions(testType: 0)
            ) { report(self.dictFailureText($0)) }
        }
        // Test type 1 is the one you send the email for, so the address it
        // will come from has to be known up front.
        expectRejected("senderEmail") { report in
            sdk.createInboxPlacementTest(
                name: "Launch",
                options: ZBCreateInboxPlacementTestOptions(testType: 1)
            ) { report(self.dictFailureText($0)) }
        }
        expectRejected("senderEmail") { report in
            sdk.createInboxPlacementTest(
                name: "Launch",
                options: ZBCreateInboxPlacementTestOptions(testType: 1, senderEmail: " ")
            ) { report(self.dictFailureText($0)) }
        }
        // Test types 2 and 3 do not need one.
        let noSender = send { finish in
            sdk.createInboxPlacementTest(
                name: "Launch",
                options: ZBCreateInboxPlacementTestOptions(testType: 3)
            ) { _ in finish() }
        }
        XCTAssertEqual(noSender.body, #"{"name":"Launch","testType":3}"#)
    }

    func testOfflineInboxPlacementListSendsPageSizeAndTheDateFilters() {
        let sdk = ZeroBounceSDK()
        sdk.initialize(apiKey: "ipt-key")

        let listed = send { finish in
            sdk.listInboxPlacementTests(
                options: ZBListInboxPlacementTestsOptions(
                    status: "running",
                    createdAfter: "2026-01-01",
                    createdBefore: "2026-02-01",
                    page: 2,
                    pageSize: 100
                )
            ) { _ in finish() }
        }
        XCTAssertEqual(listed.path, "/api/ipt/tests")
        XCTAssertEqual(listed.authHeader, "Bearer ipt-key")
        XCTAssertTrue(listed.query.contains("status=running"), listed.query)
        XCTAssertTrue(listed.query.contains("createdAfter=2026-01-01"), listed.query)
        XCTAssertTrue(listed.query.contains("createdBefore=2026-02-01"), listed.query)
        XCTAssertTrue(listed.query.contains("page=2"), listed.query)
        // LIVE: page_size paginates; pageSize is accepted and ignored.
        XCTAssertTrue(listed.query.contains("page_size=100"), listed.query)
        XCTAssertFalse(listed.query.contains("pageSize="), listed.query)

        expectRejected("status") { report in
            sdk.listInboxPlacementTests(
                options: ZBListInboxPlacementTestsOptions(status: "done")
            ) { report(self.dictFailureText($0)) }
        }
        expectRejected("page_size") { report in
            sdk.listInboxPlacementTests(
                options: ZBListInboxPlacementTestsOptions(pageSize: 0)
            ) { report(self.dictFailureText($0)) }
        }
        expectRejected("page_size") { report in
            sdk.listInboxPlacementTests(
                options: ZBListInboxPlacementTestsOptions(pageSize: 101)
            ) { report(self.dictFailureText($0)) }
        }
        // 1 and 100 are both inside the bound.
        let smallest = send { finish in
            sdk.listInboxPlacementTests(
                options: ZBListInboxPlacementTestsOptions(pageSize: 1)
            ) { _ in finish() }
        }
        XCTAssertTrue(smallest.query.contains("page_size=1"), smallest.query)
    }

    func testOfflineListEvaluatorUsesItsOwnBaseUrlAndEncodesTheFileId() {
        let sdk = ZeroBounceSDK()
        sdk.initialize(apiKey: "eval-key")

        let sent = send { finish in
            sdk.getListEvaluatorResult(fileId: "a b/c") { _ in finish() }
        }
        XCTAssertEqual(sent.host, "bulkapi.zerobounce.net")
        // The file id is one path segment, so a slash in it must stay encoded
        // and a space must not become a plus.
        // URL.path drops the trailing slash and decodes %2F, so assert on the
        // encoded path, which is what goes on the wire.
        XCTAssertTrue(sent.rawPath.contains("/v2/listevaluator/a%20b%2Fc/"), sent.rawPath)

        expectRejected("file_id") { report in
            sdk.getListEvaluatorResult(fileId: "   ") { report(self.dictFailureText($0)) }
        }

        // It is a separate host, not a path built from the bulk base.
        sdk.setListEvaluatorBaseUrl("https://bulk.example.test/v2/listevaluator")
        let overridden = send { finish in
            sdk.getListEvaluatorResult(fileId: "fid") { _ in finish() }
        }
        XCTAssertEqual(overridden.host, "bulk.example.test")
    }

    func testOfflineInboxPlacementUsesItsOwnHostAndCamelCaseJson() {
        let sdk = ZeroBounceSDK()
        sdk.initialize(apiKey: "ipt-key")

        let providers = send { finish in sdk.getInboxPlacementProviders { _ in finish() } }
        XCTAssertEqual(providers.path, "/api/ipt/providers")
        // LIVE: the key travels in an Authorization: Bearer header. Sent as an
        // api_key query parameter the request is rejected as unauthorized, and
        // the key would end up in whatever logs the query string.
        XCTAssertEqual(providers.authHeader, "Bearer ipt-key")
        XCTAssertFalse(providers.query.contains("api_key="), providers.query)

        XCTAssertEqual(send { finish in sdk.getInboxPlacementTestTypes { _ in finish() } }.path, "/api/ipt/test-types")

        let created = send { finish in
            sdk.createInboxPlacementTest(
                name: "Launch",
                options: ZBCreateInboxPlacementTestOptions(
                    testType: 1,
                    senderEmail: "news@example.com",
                    webhookUrl: "https://example.com/ipt"
                )
            ) { _ in finish() }
        }
        XCTAssertEqual(created.method, "POST")
        XCTAssertEqual(created.path, "/api/ipt/test")
        // Bodies are camelCase JSON, and unset fields are left out.
        XCTAssertEqual(
            created.body,
            #"{"name":"Launch","senderEmail":"news@example.com","testType":1,"webhookUrl":"https:\/\/example.com\/ipt"}"#
        )
        XCTAssertFalse(created.body.contains("providerIds"), created.body)
        XCTAssertFalse(created.body.contains("seedIds"), created.body)

        let listed = send { finish in
            sdk.listInboxPlacementTests(
                options: ZBListInboxPlacementTestsOptions(status: "finished", page: 1, pageSize: 25)
            ) { _ in finish() }
        }
        // LIVE: the listing is GET /tests (plural). /test is the single-test
        // path and answers 'Method "GET" not allowed'.
        XCTAssertEqual(listed.path, "/api/ipt/tests")
        XCTAssertTrue(listed.query.contains("status=finished"), listed.query)
        XCTAssertTrue(listed.query.contains("page=1"), listed.query)
        // LIVE: the page size is page_size. Sent as pageSize it is accepted
        // and then ignored, and the whole list comes back unpaginated.
        XCTAssertTrue(listed.query.contains("page_size=25"), listed.query)
        XCTAssertFalse(listed.query.contains("pageSize="), listed.query)

        let bare = send { finish in sdk.listInboxPlacementTests { _ in finish() } }
        XCTAssertFalse(bare.query.contains("status="), bare.query)
        XCTAssertFalse(bare.query.contains("page="), bare.query)

        let deleted = send { finish in
            sdk.deleteInboxPlacementTest(testId: "a b/c") { _ in finish() }
        }
        XCTAssertEqual(deleted.method, "DELETE")
        XCTAssertTrue(deleted.rawPath.contains("/api/ipt/test/a%20b%2Fc"), deleted.rawPath)

        let webhook = send { finish in
            sdk.setInboxPlacementWebhook(webhookUrl: "https://example.com/ipt") { _ in finish() }
        }
        XCTAssertEqual(webhook.method, "PUT")
        XCTAssertEqual(webhook.path, "/api/ipt/webhook")
        XCTAssertTrue(webhook.body.contains("webhookUrl"), webhook.body)

        XCTAssertEqual(send { finish in sdk.getInboxPlacementWebhook { _ in finish() } }.path, "/api/ipt/webhook")

        expectRejected("test_id") { report in
            sdk.getInboxPlacementTest(testId: "   ") { report(self.dictFailureText($0)) }
        }
        expectRejected("name") { report in
            sdk.createInboxPlacementTest(name: " ") { report(self.dictFailureText($0)) }
        }
        expectRejected("webhook_url") { report in
            sdk.setInboxPlacementWebhook(webhookUrl: "") { report(self.dictFailureText($0)) }
        }
    }

    func testOfflineInboxPlacementDetailErrorBecomesTheMessage() {
        let sdk = ZeroBounceSDK()
        sdk.initialize(apiKey: "ipt-detail")

        OfflineURLProtocol.records = []
        var message = ""
        let done = expectation(description: "detail error")
        sdk.getInboxPlacementTest(testId: "123") { result in
            if case .Failure(let error) = result { message = self.shortMessage(error) }
            done.fulfill()
        }
        wait(for: [done], timeout: 5)

        XCTAssertTrue(message.contains("Inbox placement test not found."), message)
    }

    /// Every Inbox Placement method, with arguments that pass the local
    /// checks.
    private func inboxPlacementCalls(
        _ sdk: ZeroBounceSDK
    ) -> [(String, (@escaping (ZeroBounceSDK.ZBDictionaryResult) -> ()) -> ())] {
        [
            ("getInboxPlacementProviders", { sdk.getInboxPlacementProviders(completion: $0) }),
            ("getInboxPlacementTestTypes", { sdk.getInboxPlacementTestTypes(completion: $0) }),
            ("createInboxPlacementTest", { sdk.createInboxPlacementTest(name: "Launch", completion: $0) }),
            ("getInboxPlacementTest", { sdk.getInboxPlacementTest(testId: "123", completion: $0) }),
            ("listInboxPlacementTests", { sdk.listInboxPlacementTests(completion: $0) }),
            ("deleteInboxPlacementTest", { sdk.deleteInboxPlacementTest(testId: "123", completion: $0) }),
            ("getInboxPlacementWebhook", { sdk.getInboxPlacementWebhook(completion: $0) }),
            ("setInboxPlacementWebhook", { sdk.setInboxPlacementWebhook(webhookUrl: "https://example.com/hook", completion: $0) }),
        ]
    }

    private func dictionaryOutcome(
        _ name: String,
        _ call: (@escaping (ZeroBounceSDK.ZBDictionaryResult) -> ()) -> ()
    ) -> ZeroBounceSDK.ZBDictionaryResult? {
        OfflineURLProtocol.records = []
        var outcome: ZeroBounceSDK.ZBDictionaryResult?
        let done = expectation(description: name)
        call { result in
            outcome = result
            done.fulfill()
        }
        wait(for: [done], timeout: 5)
        return outcome
    }

    /// LIVE: a dead or drained key gets an HTTP 200 whose body is only
    /// {"error": ...}. On the Inbox Placement Tester that came back as a
    /// result holding the error; like every other JSON call it is an
    /// `.httpError` with status 200.
    func testOfflineADeadKeyIsAFailureOnEveryInboxPlacementCall() throws {
        let sdk = ZeroBounceSDK()
        sdk.initialize(apiKey: "dead-key-ipt")
        let calls = inboxPlacementCalls(sdk)
        let declared = try publicRequestMethodsInSources().keys.filter { $0.contains("InboxPlacement") }
        XCTAssertEqual(Set(calls.map { $0.0 }), Set(declared), "every Inbox Placement method must be checked")
        for (name, call) in calls {
            let outcome = dictionaryOutcome(name, call)
            guard case .Failure(let error)? = outcome else {
                XCTFail("\(name) returned \(String(describing: outcome))")
                continue
            }
            guard case .httpError(let message, let statusCode)? = error as? ZBError else {
                XCTFail("\(name): \(error)")
                continue
            }
            XCTAssertEqual(statusCode, 200, name)
            XCTAssertEqual(message, "Invalid API key or your account ran out of credits", name)
        }
    }

    /// A DELETE may answer a 2xx with no body at all; that is a success. Any
    /// other status with no body is still an error with that status, and so
    /// is an empty 2xx to any other method, which has lost its result.
    func testOfflineInboxPlacementEmptyBodyIsASuccessOnlyForA2xxDelete() {
        for status in [200, 204] {
            let sdk = ZeroBounceSDK()
            sdk.initialize(apiKey: "ipt-empty-\(status)-delete")
            let outcome = dictionaryOutcome("DELETE \(status)") { sdk.deleteInboxPlacementTest(testId: "123", completion: $0) }
            XCTAssertEqual(OfflineURLProtocol.records.first?.method, "DELETE")
            guard case .Success(let body)? = outcome else {
                XCTFail("an empty \(status) DELETE should succeed: \(String(describing: outcome))")
                continue
            }
            XCTAssertTrue(body.isEmpty, "\(body)")
        }
        for status in [401, 404, 500] {
            let sdk = ZeroBounceSDK()
            sdk.initialize(apiKey: "ipt-empty-\(status)-delete")
            let outcome = dictionaryOutcome("DELETE \(status)") { sdk.deleteInboxPlacementTest(testId: "123", completion: $0) }
            guard case .Failure(let error)? = outcome else {
                XCTFail("an empty \(status) DELETE should fail: \(String(describing: outcome))")
                continue
            }
            XCTAssertEqual((error as? ZBError)?.statusCode, status, "\(error)")
        }
        for status in [200, 204] {
            let sdk = ZeroBounceSDK()
            sdk.initialize(apiKey: "ipt-empty-\(status)-other")
            for (name, call) in inboxPlacementCalls(sdk) where name != "deleteInboxPlacementTest" {
                let outcome = dictionaryOutcome(name, call)
                XCTAssertNotEqual(OfflineURLProtocol.records.first?.method, "DELETE", name)
                guard case .Failure(let error)? = outcome else {
                    XCTFail("\(name): an empty \(status) should fail: \(String(describing: outcome))")
                    continue
                }
                XCTAssertEqual((error as? ZBError)?.statusCode, status, "\(name): \(error)")
            }
        }
    }

    func testOfflineStreamingDownloadWritesStraightToDisk() {
        let sdk = ZeroBounceSDK()
        sdk.initialize(apiKey: "stream-key")
        let path = NSTemporaryDirectory() + "zb-offline-stream.csv"
        try? FileManager.default.removeItem(atPath: path)

        var saved: String?
        var done = expectation(description: "streamed")
        sdk.getFileStreaming(fileId: "fid", downloadPath: path) { result in
            if case .Success(let response) = result { saved = response.localFilePath }
            done.fulfill()
        }
        wait(for: [done], timeout: 5)
        XCTAssertEqual(saved, path)
        XCTAssertTrue((try? String(contentsOfFile: path, encoding: .utf8))?.hasPrefix("email") == true)
        try? FileManager.default.removeItem(atPath: path)

        // getfile answers an unknown or deleted id with a JSON error rather
        // than a file, so the probe must catch it and leave nothing behind.
        let failing = ZeroBounceSDK()
        failing.initialize(apiKey: "success-false")
        var message = ""
        done = expectation(description: "streamed error")
        failing.getFileStreaming(fileId: "fid", downloadPath: path) { result in
            if case .Failure(let error) = result {
                message = (error as? LocalizedError)?.errorDescription ?? "\(error)"
            }
            done.fulfill()
        }
        wait(for: [done], timeout: 5)
        XCTAssertTrue(message.contains("File cannot be found"), message)
        XCTAssertFalse(FileManager.default.fileExists(atPath: path))

        done = expectation(description: "blank path")
        sdk.getFileStreaming(fileId: "fid", downloadPath: " ") { result in
            if case .Failure(let error) = result {
                message = (error as? LocalizedError)?.errorDescription ?? "\(error)"
            }
            done.fulfill()
        }
        wait(for: [done], timeout: 5)
        XCTAssertTrue(message.contains("downloadPath"), message)
    }

    // MARK: Release fixes (2.2.0)

    /// Synthesized `Decodable` skips a `let` that already has a value, so
    /// `activeInDays`, `activeFirstSeen`, `freeEmail`, `mxFound` and
    /// `catchallDomain` were never read: `active_in_days: "30"` came back nil
    /// and `free_email: true` came back false.
    func testValidateResponseReadsActivityAndTheBooleanFields() throws {
        func decode(_ fields: String) throws -> ZBValidateResponse {
            let json = #"{"address":"a@example.com","status":"valid","processed_at":"2010-01-01"\#(fields)}"#
            return try JSONDecoder().decode(ZBValidateResponse.self, from: Data(json.utf8))
        }
        let full = try decode(#","active_in_days":"30","active_first_seen":"2024-01-15","free_email":true,"mx_found":"true","catchall_domain":true"#)
        XCTAssertEqual(full.activeInDays, "30")
        XCTAssertEqual(full.activeFirstSeen, "2024-01-15")
        XCTAssertTrue(full.freeEmail)
        // The API sends mx_found as the string "true" rather than a boolean.
        XCTAssertTrue(full.mxFound)
        XCTAssertEqual(full.catchallDomain, true)

        let strings = try decode(#","free_email":"True","mx_found":"false","catchall_domain":"false","active_in_days":180"#)
        XCTAssertTrue(strings.freeEmail)
        XCTAssertFalse(strings.mxFound)
        XCTAssertEqual(strings.catchallDomain, false)
        XCTAssertEqual(strings.activeInDays, "180")

        // Absent or null: the default, and the rest of the response still
        // decodes.
        let absent = try decode("")
        XCTAssertNil(absent.activeInDays)
        XCTAssertNil(absent.activeFirstSeen)
        XCTAssertFalse(absent.freeEmail)
        XCTAssertFalse(absent.mxFound)
        XCTAssertNil(absent.catchallDomain)
        let nulls = try decode(#","free_email":null,"mx_found":null,"catchall_domain":null,"active_in_days":null,"active_first_seen":null"#)
        XCTAssertFalse(nulls.freeEmail)
        XCTAssertFalse(nulls.mxFound)
        XCTAssertNil(nulls.catchallDomain)
        XCTAssertNil(nulls.activeInDays)
        XCTAssertEqual(nulls.status, .valid)
        // E7: any other value is a wrong type, not a silent default.
        for odd in [#","mx_found":"maybe""#, #","free_email":1"#, #","catchall_domain":[]"#,
                    #","active_in_days":{}"#, #","active_first_seen":5.5"#, #","free_email":"yes""#] {
            XCTAssertThrowsError(try decode(odd), odd)
        }

        // Through validate, and through a batch.
        let encoded = try JSONEncoder().encode(full)
        XCTAssertEqual(try JSONDecoder().decode(ZBValidateResponse.self, from: encoded), full)
        let batch = #"{"email_batch":[{"address":"a@example.com","status":"valid","processed_at":"2010-01-01","active_in_days":"30","free_email":true}],"errors":[]}"#
        let decodedBatch = try JSONDecoder().decode(ZBValidateBatchResponse.self, from: Data(batch.utf8))
        XCTAssertEqual(decodedBatch.emailBatch.first?.activeInDays, "30")
        XCTAssertEqual(decodedBatch.emailBatch.first?.freeEmail, true)
    }

    /// The release notes promise a 120 s timeout on API requests, but the
    /// downloads, the GETs built from a bare URL and every upload were left at
    /// URLRequest's default of 60.
    func testEveryRequestTimesOutAfter120Seconds() throws {
        let csv = Data("email\na@example.com\n".utf8)
        let byPath = try ZBMultiPartRequest.createFileRequest(
            url: "https://bulkapi.zerobounce.net/v2/sendfile", parameters: ["api_key": "k"],
            filePathKey: "file", paths: [writeTemporaryCsv("zb-timeout-path.csv")]
        )
        XCTAssertEqual(byPath.timeoutInterval, 120)
        let byData = try ZBMultiPartRequest.createFileRequestWithData(
            url: "https://bulkapi.zerobounce.net/v2/sendfile", parameters: ["api_key": "k"],
            filePathKey: "file", fileData: csv, fileName: "list.csv"
        )
        XCTAssertEqual(byData.timeoutInterval, 120)

        let sdk = ZeroBounceSDK()
        sdk.initialize(apiKey: "timeout-key")
        let csvPath = writeTemporaryCsv("zb-timeout-upload.csv")
        let download = NSTemporaryDirectory() + "zb-timeout-download.csv"
        var finderOptions = ZBEmailFinderSendFileOptions()
        finderOptions.firstNameColumn = 2
        let calls: [(String, (@escaping () -> ()) -> ())] = [
            ("getFile", { done in sdk.getFile(fileId: "f") { _ in done() } }),
            ("scoringGetFile", { done in sdk.scoringGetFile(fileId: "f") { _ in done() } }),
            ("emailFinderGetFile", { done in sdk.emailFinderGetFile(fileId: "f", downloadPath: download) { _ in done() } }),
            ("domainSearchGetFile", { done in sdk.domainSearchGetFile(fileId: "f", downloadPath: download) { _ in done() } }),
            ("listFilters", { done in sdk.listFilters { _ in done() } }),
            ("getListEvaluatorResult", { done in sdk.getListEvaluatorResult(fileId: "f") { _ in done() } }),
            ("sendFile path", { done in sdk.sendFile(filePath: csvPath, emailAddressColumn: 1) { _ in done() } }),
            ("sendFile data", { done in
                sdk.sendFile(fileData: csv, fileName: "list.csv", emailAddressColumn: 1) { _ in done() }
            }),
            ("scoringSendFile", { done in sdk.scoringSendFile(filePath: csvPath, emailAddressColumn: 1) { _ in done() } }),
            ("sendEmailFinderFile", { done in
                sdk.sendEmailFinderFile(filePath: csvPath, domainColumn: 1, options: finderOptions) { _ in done() }
            }),
            ("sendListEvaluatorFileData", { done in
                sdk.sendListEvaluatorFileData(fileData: csv, fileName: "list.csv", emailAddressColumn: 1) { _ in done() }
            }),
            ("getCredits", { done in sdk.getCredits { _ in done() } }),
            ("getFileStreaming", { done in sdk.getFileStreaming(fileId: "f", downloadPath: download) { _ in done() } }),
        ]
        for (name, call) in calls {
            XCTAssertEqual(send(call).timeout, 120, name)
        }
        try? FileManager.default.removeItem(atPath: download)
    }

    /// The Inbox Placement Tester sent "Authorization: Bearer " with an empty
    /// key instead of reporting notInitialized like every other call.
    func testInboxPlacementRejectsAMissingOrEmptyKeyBeforeSending() {
        let empty = ZeroBounceSDK()
        empty.initialize(apiKey: "")
        let uninitialized = ZeroBounceSDK()
        for sdk in [empty, uninitialized] {
            let calls: [(@escaping (String?) -> ()) -> ()] = [
                { report in sdk.getInboxPlacementProviders { report(self.dictFailureText($0)) } },
                { report in sdk.getInboxPlacementTestTypes { report(self.dictFailureText($0)) } },
                { report in sdk.createInboxPlacementTest(name: "Launch") { report(self.dictFailureText($0)) } },
                { report in sdk.getInboxPlacementTest(testId: "123") { report(self.dictFailureText($0)) } },
                { report in sdk.listInboxPlacementTests { report(self.dictFailureText($0)) } },
                { report in sdk.deleteInboxPlacementTest(testId: "123") { report(self.dictFailureText($0)) } },
                { report in sdk.getInboxPlacementWebhook { report(self.dictFailureText($0)) } },
                { report in
                    sdk.setInboxPlacementWebhook(webhookUrl: "https://example.com/hook") { report(self.dictFailureText($0)) }
                },
            ]
            for call in calls {
                expectRejected("notInitialized", call)
            }
        }
    }

    /// A URLProtocol registered globally does not reach the SDK's own session,
    /// so apps need a supported way to put one on it.
    func testSessionConfigurationIsTheWayToStubRequests() {
        // A session with no stub on it, as an app starts with.
        ZeroBounceSDK.urlSession = ZeroBounceSDK.makeSession()
        let configuration = URLSessionConfiguration.ephemeral
        configuration.protocolClasses = [OfflineURLProtocol.self]
        ZeroBounceSDK.setSessionConfiguration(configuration)
        // The caller's configuration object is left as it was given.
        XCTAssertEqual(configuration.protocolClasses?.count, 1)

        let sdk = ZeroBounceSDK()
        sdk.initialize(apiKey: "hooked-key")
        let record = send { done in sdk.getCredits { _ in done() } }
        XCTAssertEqual(record.apiKey, "hooked-key")
        XCTAssertEqual(record.timeout, 120)

        // nil goes back to the default session, which carries no stub.
        ZeroBounceSDK.setSessionConfiguration(nil)
        let restored = ZeroBounceSDK.urlSession.configuration.protocolClasses ?? []
        XCTAssertFalse(restored.contains { ObjectIdentifier($0) == ObjectIdentifier(OfflineURLProtocol.self) })
        XCTAssertEqual(ZeroBounceSDK.urlSession.configuration.timeoutIntervalForRequest, 120)
    }

    private func writeTemporaryCsv(_ name: String) -> String {
        let path = NSTemporaryDirectory() + name
        try? "email\na@example.com\n".write(toFile: path, atomically: true, encoding: .utf8)
        return path
    }
}

/// Offline tests for the Warmup API client.
///
/// Every request is answered by `OfflineURLProtocol`; nothing here reaches the
/// live API. The assertions are on the url, the method, the body and the one
/// header that actually went out.
final class OfflineWarmupTests: XCTestCase {
    private var liveSession: URLSession!
    private let root = "/api/v1/warmup"

    override func setUp() {
        super.setUp()
        OfflineURLProtocol.enabled = true
        OfflineURLProtocol.records = []
        liveSession = ZeroBounceSDK.urlSession
        ZeroBounceSDK.urlSession = ZeroBounceSDK.makeSession(protocolClasses: [OfflineURLProtocol.self])
    }

    override func tearDown() {
        OfflineURLProtocol.enabled = false
        ZeroBounceSDK.urlSession = liveSession
        super.tearDown()
    }

    private func client(_ key: String = "warm-key") -> ZeroBounceWarmup {
        let warmup = ZeroBounceWarmup()
        warmup.initialize(apiKey: key)
        return warmup
    }

    /// Runs one call and hands back the single request it sent.
    private func send(_ block: (@escaping () -> ()) -> ()) -> OfflineRecord {
        OfflineURLProtocol.records = []
        let done = expectation(description: "request finished")
        block { done.fulfill() }
        wait(for: [done], timeout: 5)
        XCTAssertEqual(OfflineURLProtocol.records.count, 1)
        return OfflineURLProtocol.records[0]
    }

    /// Runs one call that must be rejected before any request is sent.
    private func expectRejected(
        _ fragment: String,
        file: StaticString = #file,
        line: UInt = #line,
        _ block: (@escaping (String?) -> ()) -> ()
    ) {
        OfflineURLProtocol.records = []
        var message: String?
        let done = expectation(description: "rejected: \(fragment)")
        block { text in
            message = text
            done.fulfill()
        }
        wait(for: [done], timeout: 5)
        XCTAssertNotNil(message, "expected a failure mentioning \(fragment)", file: file, line: line)
        XCTAssertTrue(message?.contains(fragment) == true, message ?? "", file: file, line: line)
        XCTAssertEqual(OfflineURLProtocol.records.count, 0, "no request should have been sent", file: file, line: line)
    }

    private func failureText(_ result: ZeroBounceWarmup.ZBWarmupResult) -> String? {
        if case .Failure(let error) = result {
            return (error as? LocalizedError)?.errorDescription ?? "\(error)"
        }
        return nil
    }

    func testEveryCallCarriesTheApiKeyHeaderAndItsOwnHost() {
        let warmup = client()
        let sent = send { finish in warmup.listSendingAccounts { _ in finish() } }

        XCTAssertEqual(sent.method, "GET")
        // Its own host and base path, not the validation API's.
        XCTAssertEqual(sent.host, "warmup-api.zerobounce.net")
        XCTAssertEqual(sent.path, "\(root)/sending-accounts")
        // The Warmup API authenticates with an API-Key header; the validation
        // api_key never appears.
        XCTAssertEqual(sent.authHeader, "API-Key: warm-key")
        XCTAssertFalse(sent.query.contains("api_key="), sent.query)
    }

    func testAnUninitializedClientSendsNothing() {
        let warmup = ZeroBounceWarmup()
        expectRejected("ZeroBounceWarmup.shared.initialize") { report in
            warmup.getSeeds { report(self.failureText($0)) }
        }

        // A key with surrounding whitespace or control characters would be
        // quoted, unredacted, in a transport error.
        warmup.initialize(apiKey: " warm-key")
        XCTAssertNil(warmup.apiKey)
        warmup.initialize(apiKey: "warm-key")
        XCTAssertEqual(warmup.apiKey, "warm-key")
    }

    func testReadsUseTheDocumentedPaths() {
        let warmup = client()

        XCTAssertEqual(
            send { finish in warmup.getSendingAccount(fromAddress: "sender@example.com") { _ in finish() } }.path,
            "\(root)/sending-account"
        )
        XCTAssertEqual(send { finish in warmup.getEngagementRules { _ in finish() } }.path, "\(root)/engagement-rules")
        XCTAssertEqual(send { finish in warmup.getSeeds { _ in finish() } }.path, "\(root)/seeds")
        XCTAssertEqual(send { finish in warmup.getProgressToday { _ in finish() } }.path, "\(root)/progress-today")
        XCTAssertEqual(send { finish in warmup.getSentToday { _ in finish() } }.path, "\(root)/sent-today")
        XCTAssertEqual(send { finish in warmup.getEmailsPerDay { _ in finish() } }.path, "\(root)/emails-per-day")
        XCTAssertEqual(
            send { finish in warmup.getStatistics(fromAddress: "sender@example.com") { _ in finish() } }.path,
            "\(root)/statistics"
        )
        XCTAssertEqual(
            send { finish in warmup.getStatisticsDetailed(cFrom: "sender@example.com") { _ in finish() } }.path,
            "\(root)/statistics-detailed"
        )
        XCTAssertEqual(
            send { finish in warmup.getFromAddressStatistics(fromAddress: "sender@example.com") { _ in finish() } }.path,
            "\(root)/from-address-statistics"
        )

        let account = send { finish in
            warmup.getSendingAccount(fromAddress: "sender@example.com") { _ in finish() }
        }
        XCTAssertTrue(account.query.contains("from_address=sender@example.com")
            || account.query.contains("from_address=sender%40example.com"), account.query)

        // c_from is one path segment here, so a slash must stay encoded.
        let custom = send { finish in warmup.getCustomEngagement(cFrom: "a b/c") { _ in finish() } }
        XCTAssertTrue(custom.rawPath.contains("\(root)/custom-engagement/a%20b%2Fc"), custom.rawPath)
    }

    func testSeedCountAnswersABareNumber() {
        let warmup = client()
        var value: Any??
        let done = expectation(description: "seed count")
        warmup.getSeedCount { result in
            if case .Success(let object) = result { value = object }
            done.fulfill()
        }
        wait(for: [done], timeout: 5)
        XCTAssertEqual((value ?? nil) as? Int, 42)
    }

    func testEmptySuccessesComeBackAsNil() {
        // 204 and an empty 200 are the documented empty successes.
        let warmup = client("warm-empty")
        var wasSuccess = false
        var value: Any??
        let done = expectation(description: "empty success")
        warmup.getSentToday { result in
            if case .Success(let object) = result {
                wasSuccess = true
                value = object
            }
            done.fulfill()
        }
        wait(for: [done], timeout: 5)
        XCTAssertTrue(wasSuccess)
        XCTAssertNil(value ?? nil)
    }

    func testAddSendingAccount() {
        let warmup = client()

        let selfManaged = send { finish in
            warmup.addSendingAccount(
                fromAddress: "sender@example.com",
                onboardingModel: ZeroBounceWarmup.selfManaged,
                options: ZBWarmupAddSendingAccountOptions(engagementRuleId: 2, ignoreConflict: true)
            ) { _ in finish() }
        }
        XCTAssertEqual(selfManaged.method, "POST")
        XCTAssertEqual(selfManaged.path, "\(root)/sending-accounts")
        XCTAssertTrue(selfManaged.body.contains("\"onboarding_model\":\"self_managed\""), selfManaged.body)
        XCTAssertTrue(selfManaged.body.contains("\"engagement_rule_id\":2"), selfManaged.body)
        XCTAssertTrue(selfManaged.body.contains("\"ignore_conflict\":true"), selfManaged.body)

        // A self-managed account needs an engagement rule, and the ZB managed
        // extras belong to the other model.
        expectRejected("engagement_rule_id") { report in
            warmup.addSendingAccount(
                fromAddress: "sender@example.com",
                onboardingModel: ZeroBounceWarmup.selfManaged
            ) { report(self.failureText($0)) }
        }
        expectRejected("zb_managed") { report in
            warmup.addSendingAccount(
                fromAddress: "sender@example.com",
                onboardingModel: ZeroBounceWarmup.selfManaged,
                options: ZBWarmupAddSendingAccountOptions(
                    engagementRuleId: 0,
                    emailContent: ZBWarmupEmailContent(companyName: "Example")
                )
            ) { report(self.failureText($0)) }
        }
        expectRejected("onboarding_model") { report in
            warmup.addSendingAccount(fromAddress: "sender@example.com", onboardingModel: "whatever") {
                report(self.failureText($0))
            }
        }

        let managed = send { finish in
            warmup.addSendingAccount(
                fromAddress: "sender@example.com",
                onboardingModel: ZeroBounceWarmup.zbManaged,
                options: ZBWarmupAddSendingAccountOptions(
                    emailContent: ZBWarmupEmailContent(
                        companyName: "Example",
                        typesOfEmails: ["newsletter", "marketing"]
                    ),
                    managedSending: ZBWarmupManagedSending(
                        weekdaysOnly: true,
                        timezoneOffsetHours: 3,
                        warmupStartDate: "2026-11-02"
                    )
                )
            ) { _ in finish() }
        }
        XCTAssertTrue(managed.body.contains("\"company_name\":\"Example\""), managed.body)
        XCTAssertTrue(managed.body.contains("\"types_of_emails\":[\"newsletter\",\"marketing\"]"), managed.body)
        XCTAssertTrue(managed.body.contains("\"timezone_offset\":3"), managed.body)
        XCTAssertTrue(managed.body.contains("\"warmup_start_date\":\"2026-11-02\""), managed.body)
        XCTAssertFalse(managed.body.contains("engagement_rule_id"), managed.body)

        expectRejected("types_of_emails") { report in
            warmup.addSendingAccount(
                fromAddress: "sender@example.com",
                onboardingModel: ZeroBounceWarmup.zbManaged,
                options: ZBWarmupAddSendingAccountOptions(
                    emailContent: ZBWarmupEmailContent(typesOfEmails: ["postcards"])
                )
            ) { report(self.failureText($0)) }
        }
        expectRejected("timezone_offset") { report in
            warmup.addSendingAccount(
                fromAddress: "sender@example.com",
                onboardingModel: ZeroBounceWarmup.zbManaged,
                options: ZBWarmupAddSendingAccountOptions(
                    managedSending: ZBWarmupManagedSending(timezoneOffsetHours: 15)
                )
            ) { report(self.failureText($0)) }
        }
        expectRejected("warmup_start_date") { report in
            warmup.addSendingAccount(
                fromAddress: "sender@example.com",
                onboardingModel: ZeroBounceWarmup.zbManaged,
                options: ZBWarmupAddSendingAccountOptions(
                    managedSending: ZBWarmupManagedSending(warmupStartDate: "02/11/2026")
                )
            ) { report(self.failureText($0)) }
        }
    }

    /// The documented zb_managed payload (warmup-api/adding-a-sending-account),
    /// with every field set, and a fractional timezone_offset of -11.0 to 14.0.
    func testAddSendingAccountZbManagedSendsTheDocumentedPayload() {
        let warmup = client()

        func managed(_ offset: Double?) -> ZBWarmupAddSendingAccountOptions {
            ZBWarmupAddSendingAccountOptions(
                emailContent: ZBWarmupEmailContent(
                    companyName: "Example",
                    companyWebsite: "https://example.com",
                    companyDescription: "We make examples.",
                    typesOfEmails: ["transactional", "newsletter", "marketing"],
                    exampleEmail: "Hello from Example."
                ),
                managedSending: ZBWarmupManagedSending(
                    weekdaysOnly: false,
                    timezone: "Asia/Kolkata",
                    timezoneOffsetHours: offset,
                    warmupStartDate: "2026-11-02"
                )
            )
        }
        func body(_ record: OfflineRecord) -> NSDictionary {
            let object = try? JSONSerialization.jsonObject(with: Data(record.body.utf8))
            return (object as? NSDictionary) ?? [:]
        }

        let sent = send { finish in
            warmup.addSendingAccount(
                fromAddress: "sender@example.com",
                onboardingModel: ZeroBounceWarmup.zbManaged,
                options: managed(5.5)
            ) { _ in finish() }
        }
        XCTAssertEqual(sent.method, "POST")
        XCTAssertEqual(body(sent), [
            "from_address": "sender@example.com",
            "onboarding_model": "zb_managed",
            "email_content": [
                "company_name": "Example",
                "company_website": "https://example.com",
                "company_description": "We make examples.",
                "types_of_emails": ["transactional", "newsletter", "marketing"],
                "example_email": "Hello from Example."
            ],
            "managed_sending": [
                "weekdays_only": false,
                "timezone": "Asia/Kolkata",
                "timezone_offset": 5.5,
                "warmup_start_date": "2026-11-02"
            ]
        ] as NSDictionary, sent.body)
        // A strict JSON boolean and number, not strings.
        XCTAssertTrue(sent.body.contains("\"weekdays_only\":false"), sent.body)
        XCTAssertTrue(sent.body.contains("\"timezone_offset\":5.5"), sent.body)

        for offset in [3.0, -11.0, 14.0, -3.5, 5.75] {
            let accepted = send { finish in
                warmup.addSendingAccount(
                    fromAddress: "sender@example.com",
                    onboardingModel: ZeroBounceWarmup.zbManaged,
                    options: managed(offset)
                ) { _ in finish() }
            }
            let sending = body(accepted)["managed_sending"] as? NSDictionary
            XCTAssertEqual((sending?["timezone_offset"] as? NSNumber)?.doubleValue, offset, accepted.body)
        }
        for offset in [-11.5, 14.5, -12.0, 15.0, .nan, .infinity] {
            expectRejected("timezone_offset") { report in
                warmup.addSendingAccount(
                    fromAddress: "sender@example.com",
                    onboardingModel: ZeroBounceWarmup.zbManaged,
                    options: managed(offset)
                ) { report(self.failureText($0)) }
            }
        }

        // Unset fields stay off the request.
        let bare = send { finish in
            warmup.addSendingAccount(
                fromAddress: "sender@example.com",
                onboardingModel: ZeroBounceWarmup.zbManaged,
                options: managed(nil)
            ) { _ in finish() }
        }
        XCTAssertNil((body(bare)["managed_sending"] as? NSDictionary)?["timezone_offset"], bare.body)
    }

    /// 3.x code built `ZBWarmupManagedSending` with an `Int` offset and read
    /// `timezoneOffset` back; both still compile and behave as before.
    @available(*, deprecated)
    func testAddSendingAccountKeepsTheIntTimezoneOffset() {
        let warmup = client()
        let hours: Int = -5
        var sending = ZBWarmupManagedSending(weekdaysOnly: true, timezoneOffset: hours)
        XCTAssertEqual(sending.timezoneOffset, -5)
        XCTAssertEqual(sending.timezoneOffsetHours, -5.0)
        sending.timezoneOffset = 14
        XCTAssertEqual(sending.timezoneOffsetHours, 14.0)
        sending.timezoneOffsetHours = 5.5
        // A fractional offset has no Int form.
        XCTAssertNil(sending.timezoneOffset)
        sending.timezoneOffset = 7

        let sent = send { finish in
            warmup.addSendingAccount(
                fromAddress: "sender@example.com",
                onboardingModel: ZeroBounceWarmup.zbManaged,
                options: ZBWarmupAddSendingAccountOptions(managedSending: sending)
            ) { _ in finish() }
        }
        XCTAssertTrue(sent.body.contains("\"timezone_offset\":7"), sent.body)
        XCTAssertTrue(sent.body.contains("\"weekdays_only\":true"), sent.body)
    }

    func testUpdateAndDeleteSendingAccount() {
        let warmup = client()

        let updated = send { finish in
            warmup.updateSendingAccount(
                fromAddress: "sender@example.com", engagementRuleId: 1, statusId: 4, autoEnable: true
            ) { _ in finish() }
        }
        XCTAssertEqual(updated.method, "PUT")
        XCTAssertEqual(updated.path, "\(root)/sending-accounts")
        XCTAssertTrue(updated.body.contains("\"team_id\":1"), updated.body)
        XCTAssertTrue(updated.body.contains("\"status_id\":4"), updated.body)
        XCTAssertTrue(updated.body.contains("\"auto_enable\":true"), updated.body)

        let deleted = send { finish in
            warmup.deleteSendingAccount(fromAddress: "sender@example.com") { _ in finish() }
        }
        XCTAssertEqual(deleted.method, "DELETE")
        XCTAssertEqual(deleted.path, "\(root)/sending-accounts")

        // Despite the path, nothing about SMTP credentials is stored.
        let moved = send { finish in
            warmup.changeFromAddress(oldFromAddress: "old@example.com", newFromAddress: "new@example.com") { _ in finish() }
        }
        XCTAssertEqual(moved.method, "PUT")
        XCTAssertEqual(moved.path, "\(root)/smtp-credentials")
        XCTAssertTrue(moved.body.contains("\"old_from_address\":\"old@example.com\""), moved.body)

        expectRejected("engagement_rule_id") { report in
            warmup.updateSendingAccount(
                fromAddress: "sender@example.com", engagementRuleId: 9, statusId: 4, autoEnable: false
            ) { report(self.failureText($0)) }
        }
        expectRejected("status_id") { report in
            warmup.updateSendingAccount(
                fromAddress: "sender@example.com", engagementRuleId: 1, statusId: 9, autoEnable: false
            ) { report(self.failureText($0)) }
        }
        expectRejected("new_from_address") { report in
            warmup.changeFromAddress(oldFromAddress: "old@example.com", newFromAddress: " ") {
                report(self.failureText($0))
            }
        }
    }

    func testListFromAddresses() {
        let warmup = client()

        let bare = send { finish in warmup.listFromAddresses { _ in finish() } }
        XCTAssertEqual(bare.path, "\(root)/from-addresses")
        XCTAssertEqual(bare.query, "")

        let filtered = send { finish in
            warmup.listFromAddresses(
                options: ZBWarmupListFromAddressesOptions(searchFrom: "sender@example.com", offset: 20, limit: 50)
            ) { _ in finish() }
        }
        XCTAssertTrue(filtered.query.contains("offset=20"), filtered.query)
        XCTAssertTrue(filtered.query.contains("limit=50"), filtered.query)

        expectRejected("search_from") { report in
            warmup.listFromAddresses(options: ZBWarmupListFromAddressesOptions(searchFrom: "a b")) {
                report(self.failureText($0))
            }
        }
    }

    func testEngagementRules() {
        let warmup = client()

        let standard = send { finish in
            warmup.setEngagementRule(cFrom: "sender@example.com", ruleId: 3) { _ in finish() }
        }
        XCTAssertEqual(standard.method, "PUT")
        XCTAssertEqual(standard.path, "\(root)/engagement-rule")
        XCTAssertTrue(standard.body.contains("\"rule_id\":3"), standard.body)

        let created = send { finish in
            warmup.createCustomEngagement(
                cFrom: "sender@example.com", replyPct: 10, importantPct: 20, clickPct: 30
            ) { _ in finish() }
        }
        XCTAssertEqual(created.method, "POST")
        XCTAssertEqual(created.path, "\(root)/custom-engagement")
        XCTAssertTrue(created.body.contains("\"reply_pct\":10"), created.body)

        let updated = send { finish in
            warmup.updateCustomEngagement(
                cFrom: "sender@example.com", replyPct: 10, importantPct: 20, clickPct: 30
            ) { _ in finish() }
        }
        XCTAssertEqual(updated.method, "PUT")

        let removed = send { finish in
            warmup.deleteCustomEngagement(cFrom: "sender@example.com", engagementRuleId: 2) { _ in finish() }
        }
        XCTAssertEqual(removed.method, "DELETE")
        XCTAssertTrue(removed.body.contains("\"engagement_rule_id\":2"), removed.body)

        // The ranges are checked before anything is sent.
        expectRejected("reply_pct") { report in
            warmup.createCustomEngagement(cFrom: "sender@example.com", replyPct: 4, importantPct: 20, clickPct: 10) {
                report(self.failureText($0))
            }
        }
        expectRejected("important_pct") { report in
            warmup.createCustomEngagement(cFrom: "sender@example.com", replyPct: 10, importantPct: 41, clickPct: 10) {
                report(self.failureText($0))
            }
        }
        // click_pct is capped at important_pct x 1.75 as well as at 70.
        expectRejected("click_pct") { report in
            warmup.createCustomEngagement(cFrom: "sender@example.com", replyPct: 10, importantPct: 20, clickPct: 36) {
                report(self.failureText($0))
            }
        }
        // and exactly 1.75 x is still allowed.
        XCTAssertEqual(
            send { finish in
                warmup.createCustomEngagement(cFrom: "sender@example.com", replyPct: 10, importantPct: 20, clickPct: 35) { _ in finish() }
            }.path,
            "\(root)/custom-engagement"
        )
        // Falling back to the custom rule itself is not a standard rule.
        expectRejected("engagement_rule_id") { report in
            warmup.deleteCustomEngagement(cFrom: "sender@example.com", engagementRuleId: 0) {
                report(self.failureText($0))
            }
        }
    }

    func testStatisticsPerDayChecksItsDates() {
        let warmup = client()

        let ranged = send { finish in
            warmup.getStatisticsPerDay(
                fromAddress: "sender@example.com", startDate: "2026-10-01", endDate: "2026-10-07"
            ) { _ in finish() }
        }
        XCTAssertEqual(ranged.path, "\(root)/statistics-per-day")
        XCTAssertTrue(ranged.query.contains("start_date=2026-10-01"), ranged.query)
        XCTAssertTrue(ranged.query.contains("end_date=2026-10-07"), ranged.query)

        expectRejected("start_date") { report in
            warmup.getStatisticsPerDay(
                fromAddress: "sender@example.com", startDate: "10/01/2026", endDate: "2026-10-07"
            ) { report(self.failureText($0)) }
        }
        expectRejected("later than") { report in
            warmup.getStatisticsPerDay(
                fromAddress: "sender@example.com", startDate: "2026-10-08", endDate: "2026-10-07"
            ) { report(self.failureText($0)) }
        }
    }

    func testCheckDomainDmarcNeedsAnEmailAddress() {
        let warmup = client()

        let checked = send { finish in
            warmup.checkDomainDmarc(fromAddress: "sender@example.com", dkimSelector: "selector1") { _ in finish() }
        }
        XCTAssertEqual(checked.path, "\(root)/check-domain-dmarc")
        XCTAssertTrue(checked.query.contains("dkim_selector=selector1"), checked.query)

        let bare = send { finish in
            warmup.checkDomainDmarc(fromAddress: "sender@example.com") { _ in finish() }
        }
        XCTAssertFalse(bare.query.contains("dkim_selector"), bare.query)

        // LIVE: the docs describe a domain, but a bare domain is answered with
        // "Please provide a valid email address".
        expectRejected("email address") { report in
            warmup.checkDomainDmarc(fromAddress: "example.com") { report(self.failureText($0)) }
        }
    }

    func testTestSmtpConfigurationKeepsCredentialsOutOfTheError() {
        let warmup = client()

        let sent = send { finish in
            warmup.testSmtpConfiguration(
                fromAddress: "sender@example.com", username: "sender@example.com",
                password: "sekrit", server: "smtp.example.com", port: 587
            ) { _ in finish() }
        }
        XCTAssertEqual(sent.method, "POST")
        XCTAssertEqual(sent.path, "\(root)/test-smtp-configuration")
        XCTAssertTrue(sent.body.contains("\"port\":587"), sent.body)

        expectRejected("port") { report in
            warmup.testSmtpConfiguration(
                fromAddress: "sender@example.com", username: "sender@example.com",
                password: "sekrit", server: "smtp.example.com", port: 0
            ) { report(self.failureText($0)) }
        }

        // LIVE: a failed SMTP login is answered with HTTP 500, and the
        // password must not travel out in the error.
        let failing = client("warm-500")
        var message = ""
        var status: Int?
        let done = expectation(description: "smtp failure")
        failing.testSmtpConfiguration(
            fromAddress: "sender@example.com", username: "sender@example.com",
            password: "sekrit", server: "smtp.example.com", port: 587
        ) { result in
            if case .Failure(let error) = result {
                message = (error as? LocalizedError)?.errorDescription ?? "\(error)"
                status = (error as? ZBError)?.statusCode
            }
            done.fulfill()
        }
        wait(for: [done], timeout: 5)
        XCTAssertEqual(status, 500)
        XCTAssertFalse(message.contains("sekrit"), message)
        XCTAssertTrue(message.contains("***"), message)
    }

    func testCsvDownloads() {
        let warmup = client()

        var seeds = ""
        var done = expectation(description: "seeds csv")
        warmup.downloadSeeds { result in
            if case .Success(let text) = result { seeds = text }
            done.fulfill()
        }
        wait(for: [done], timeout: 5)
        XCTAssertTrue(seeds.hasPrefix("seed,provider"), seeds)

        var stats = ""
        done = expectation(description: "statistics csv")
        warmup.downloadStatistics(cFrom: "sender@example.com") { result in
            if case .Success(let text) = result { stats = text }
            done.fulfill()
        }
        wait(for: [done], timeout: 5)
        XCTAssertTrue(stats.hasPrefix("date,sent"), stats)

        // An error comes back as JSON, so it is not a file.
        let failing = client("warm-json-download")
        var message = ""
        done = expectation(description: "json instead of csv")
        failing.downloadSeeds { result in
            if case .Failure(let error) = result {
                message = (error as? LocalizedError)?.errorDescription ?? "\(error)"
            }
            done.fulfill()
        }
        wait(for: [done], timeout: 5)
        XCTAssertTrue(message.contains("nothing here"), message)
    }

    func testAnUnknownResourceKeepsItsStatusAndHidesTheKey() {
        let warmup = client("warm-404")
        var status: Int?
        var message = ""
        let done = expectation(description: "unknown resource")
        warmup.getCustomEngagement(cFrom: "no-such-address@example.com") { result in
            if case .Failure(let error) = result {
                status = (error as? ZBError)?.statusCode
                message = (error as? LocalizedError)?.errorDescription ?? "\(error)"
            }
            done.fulfill()
        }
        wait(for: [done], timeout: 5)
        XCTAssertEqual(status, 404)
        XCTAssertFalse(message.contains("warm-404"), message)
    }

    func testBlankArgumentsAreRejectedBeforeSending() {
        let warmup = client()

        expectRejected("from_address") { report in
            warmup.getSendingAccount(fromAddress: "  ") { report(self.failureText($0)) }
        }
        expectRejected("c_from") { report in
            warmup.getStatisticsDetailed(cFrom: "  ") { report(self.failureText($0)) }
        }
        // A path segment of "." or ".." would walk the request out of the
        // endpoint it was meant for.
        expectRejected("c_from") { report in
            warmup.getCustomEngagement(cFrom: "..") { report(self.failureText($0)) }
        }
    }
}


/// Transport rules that hold for every public request method: HTTPS only, no
/// redirects, an explicit timeout, base URLs without a trailing slash.
///
/// Every request is answered by `OfflineURLProtocol`; nothing here reaches the
/// live API.
/// The public request methods the SDK declares, read from its sources when
/// the test runs: every `public func` in "Zero Bounce iOS SDK/*.swift" that
/// takes a `completion` handler, by name, with how many overloads it has.
/// Sweeps that must reach every request method check themselves against
/// this, so a method added later cannot be left out of them.
func publicRequestMethodsInSources(testFile: String = #filePath) throws -> [String: Int] {
    let sources = URL(fileURLWithPath: testFile)
        .deletingLastPathComponent()
        .deletingLastPathComponent()
        .appendingPathComponent("Zero Bounce iOS SDK")
    let files = try FileManager.default.contentsOfDirectory(at: sources, includingPropertiesForKeys: nil)
        .filter { $0.pathExtension == "swift" }
    let declaration = try NSRegularExpression(pattern: #"\bpublic\s+(?:(?:static|final|class)\s+)*func\s+(\w+)\s*\("#)
    var methods: [String: Int] = [:]
    for file in files {
        // Comment lines are left out, so a doc example is not a declaration.
        let text = try String(contentsOf: file, encoding: .utf8)
            .components(separatedBy: "\n")
            .filter { !$0.trimmingCharacters(in: .whitespaces).hasPrefix("//") }
            .joined(separator: "\n") as NSString
        for match in declaration.matches(in: text as String, range: NSRange(location: 0, length: text.length)) {
            // The parameter list runs up to the body's opening brace.
            let signature = text.substring(from: match.range.upperBound).prefix { $0 != "{" }
            if signature.range(of: #"\bcompletion\s*:"#, options: .regularExpression) != nil {
                methods[text.substring(with: match.range(at: 1)), default: 0] += 1
            }
        }
    }
    return methods
}

/// One typed model with a fixture that carries every stored property of it
/// (checked by reflection in the null sweep). `required` names the fields a
/// null must fail on; every other field reads null as its empty value.
private struct TypedModelFixture {
    let name: String
    let json: String
    let required: Set<String>
    let decode: (Data) throws -> any Encodable
}

/// Fixtures written to carry every stored property of each model; the
/// documented examples above are kept as they are.
private let completeValidateJson = #"{"address":"john.doe@zerobounce.net","status":"valid","sub_status":"","account":"johndoe","domain":"zerobounce.net","did_you_mean":null,"domain_age_days":"3431","active_in_days":"30","active_first_seen":"2026-02-25","free_email":false,"mx_found":"true","mx_record":"aspmx.l.google.com","smtp_provider":"g-suite","catchall_domain":true,"firstname":"dan","lastname":"cotet","gender":"male","city":"Bucharest","region":"Bucharest","zipcode":"010000","country":"Romania","processed_at":"2026-06-18 07:05:00.033","domain_website_exists":"true","domain_registrant_company_name":"ZeroBounce","domain_detected_services":{"integrations":[{"name":"Stripe","key":"stripe","category":"Developer & Cloud"}],"services":[{"name":"Zendesk","key":"zendesk","category":"Email & Messaging"}]},"Message":null}"#
private let completeFileStatusJson = #"{"success":true,"message":null,"file_id":"aaaaaaaa-zzzz-xxxx-yyyy-5003727fffff","file_name":"Your file name.csv","upload_date":"2023-04-28T15:25:41Z","file_status":"Complete","file_phase_2_status":"Complete","complete_percentage":"100%","error_reason":null,"return_url":"Your return URL if provided when calling sendfile API"}"#

/// The documented example responses (zerobounce.net/docs, and the repo's fixtures for the
/// other typed calls), each with the call that reads it. The sweeps below run over all of them.
private func documentedExamples() -> [(String, String)] {
    return [
        ("getCredits", #"{"Credits":2375323}"#),
        ("getCredits", #"{"Credits":"-1"}"#),
        ("validate", "{\n      \"address\": \"john.doe@zerobounce.net\",\n      \"status\": \"valid\",\n      \"sub_status\": \"\",\n      \"free_email\": false,\n      \"catchall_domain\": true,\n      \"did_you_mean\": null,\n      \"account\": \"johndoe\",\n      \"domain\": \"zerobounce.net\",\n      \"domain_age_days\": \"3431\",\n      \"active_in_days\": \"30\",\n      \"active_first_seen\": \"2026-02-25\",\n      \"smtp_provider\": \"g-suite\",\n      \"mx_found\": \"true\",\n      \"mx_record\": \"aspmx.l.google.com\",\n      \"firstname\": \"dan\",\n      \"lastname\": \"cotet\",\n      \"gender\": \"male\",\n      \"country\": null,\n      \"region\": null,\n      \"city\": null,\n      \"zipcode\": null,\n      \"processed_at\": \"2026-06-18 07:05:00.033\"\n  }"),
        ("validate", #"{"address":"a@example.com","Message":"Greylisted email, we will retry"}"#),
        ("validate POST", #"{"address":"a@example.com","status":"valid","sub_status":"","free_email":false,"catchall_domain":false,"domain_age_days":"9692","mx_found":"true","firstname":"zero"}"#),
        ("validateBatch", #"{"email_batch":[{"address":"valid@example.com","status":"valid","sub_status":"","free_email":false,"did_you_mean":null,"account":null,"domain":null,"domain_age_days":"9692","smtp_provider":"example","catchall_domain":false,"mx_found":"true","mx_record":"mx.example.com","firstname":"zero","lastname":"bounce","gender":"male","country":"United States","region":"Florida","city":"West Palm Beach","zipcode":"33401","processed_at":"2023-03-23 13:30:28.105"}],"errors":[{"error":"Mock error message","email_address":"invalid@example.com"}]}"#),
        ("sendFile data", "{\n      \"success\": true,\n      \"message\": \"File Accepted\",\n      \"file_name\": \"Your file name.csv\",\n      \"file_id\": \"aaaaaaaa-zzzz-xxxx-yyyy-5003727fffff\"\n    }"),
        ("fileStatus", "{\n    \"success\": true,\n    \"file_id\": \"aaaaaaaa-zzzz-xxxx-yyyy-5003727fffff\",\n    \"file_name\": \"Your file name.csv\",\n    \"upload_date\": \"2023-04-28T15:25:41Z\",\n    \"file_status\": \"Complete\",\n    \"file_phase_2_status\": \"Complete\",\n    \"complete_percentage\": \"100%\",\n    \"return_url\": \"Your return URL if provided when calling sendfile API\"\n  }"),
        ("deleteFile", "{\n    \"success\": true,\n    \"message\": \"File Deleted\",\n    \"file_name\": \"test2\",\n    \"file_id\": \"b222a0fd-90d5-416c-8f1a-9cc3851fc823\"\n  }"),
        ("scoringSendFile data", "{\n          \"success\": true,\n          \"message\": \"File Accepted\",\n          \"file_name\": \"Your file name.csv\",\n          \"file_id\": \"aaaaaaaa-zzzz-xxxx-yyyy-5003727fffff\"\n      }"),
        ("scoringFileStatus", "{\n          \"success\": true,\n          \"file_id\": \"aaaaaaaa-zzzz-xxxx-yyyy-5003727fffff\",\n          \"file_name\": \"Your file name.csv\",\n          \"upload_date\": \"2023-04-28T15:25:41Z\",\n          \"file_status\": \"Complete\",\n          \"complete_percentage\": \"100%\",\n          \"return_url\": \"Your return URL if provided when calling sendfile API\"\n      }"),
        ("scoringDeleteFile", "{\n        \"success\": true,\n        \"message\": \"File Deleted\",\n        \"file_name\": \"test2\",\n        \"file_id\": \"b222a0fd-90d5-416c-8f1a-9cc3851fc823\"\n    }"),
        ("getApiUsage", #"{"total":10,"status_valid":10,"status_invalid":0,"sub_status_toxic":0,"start_date":"1/12/2010","end_date":"12/1/2030"}"#),
        ("getActivityData", #"{"found":true,"active_in_days":"180"}"#),
        ("scoreEmail", #"{"email":"a@example.com","score":10}"#),
        ("findEmail domain", #"{"email":"john.doe@example.com","email_confidence":"high","domain":"","company_name":"Internet Assigned Numbers Authority","did_you_mean":"","failure_reason":""}"#),
        ("findDomain domain", #"{"domain":"example.com","company_name":"","format":"first.last","confidence":"high","did_you_mean":"","failure_reason":"","other_domain_formats":[{"format":"first_last","confidence":"high"},{"format":"first","confidence":"medium"}]}"#),
        ("validateBatch", "{\n      \"email_batch\": [\n          {\n              \"address\": \"john.doe@zerobounce.net\",\n              \"status\": \"valid\",\n              \"sub_status\": \"\",\n              \"free_email\": false,\n              \"catchall_domain\": true,\n              \"did_you_mean\": null,\n              \"account\": \"johndoe\",\n              \"domain\": \"zerobounce.net\",\n              \"domain_age_days\": \"3431\",\n              \"active_in_days\": \"30\",\n              \"active_first_seen\": \"2026-02-25\",\n              \"smtp_provider\": \"g-suite\",\n              \"mx_found\": \"true\",\n              \"mx_record\": \"aspmx.l.google.com\",\n              \"firstname\": \"dan\",\n              \"lastname\": \"cotet\",\n              \"gender\": \"male\",\n              \"country\": null,\n              \"region\": null,\n              \"city\": null,\n              \"zipcode\": null,\n              \"processed_at\": \"2026-06-18 07:05:00.033\"\n          },\n          {\n              \"address\": \"invalid@example.com\",\n              \"status\": \"invalid\",\n              \"sub_status\": \"mailbox_not_found\",\n              \"free_email\": false,\n              \"did_you_mean\": null,\n              \"account\": null,\n              \"domain\": null,\n              \"domain_age_days\": \"9692\",\n              \"active_in_days\": \"365\",\n              \"active_first_seen\": \"2026-02-25\",\n              \"smtp_provider\": \"example\",\n              \"mx_found\": \"true\",\n              \"mx_record\": \"mx.example.com\",\n              \"catchall_domain\": false,\n              \"firstname\": \"zero\",\n              \"lastname\": \"bounce\",\n              \"gender\": \"male\",\n              \"country\": null,\n              \"region\": null,\n              \"city\": null,\n              \"zipcode\": null,\n              \"processed_at\": \"2020-09-17 17:43:11.830\"\n          },\n          {\n              \"address\": \"disposable@example.com\",\n              \"status\": \"do_not_mail\",\n              \"sub_status\": \"disposable\",\n              \"free_email\": false,\n              \"did_you_mean\": null,\n              \"account\": null,\n              \"domain\": null,\n              \"domain_age_days\": \"9692\",\n              \"active_in_days\": \"365\",\n              \"active_first_seen\": \"2026-02-25\",\n              \"smtp_provider\": \"example\",\n              \"mx_found\": \"true\",\n              \"mx_record\": \"mx.example.com\",\n              \"catchall_domain\": false,\n              \"firstname\": \"zero\",\n              \"lastname\": \"bounce\",\n              \"gender\": \"male\",\n              \"country\": null,\n              \"region\": null,\n              \"city\": null,\n              \"zipcode\": null,\n              \"processed_at\": \"2020-09-17 17:43:11.830\"\n          }\n      ],\n      \"errors\": []\n  }"),
        ("getApiUsage", "{\n      \"total\": 120,\n      \"status_valid\": 17,\n      \"status_invalid\": 69,\n      \"status_catch_all\": 9,\n      \"status_do_not_mail\": 16,\n      \"status_spamtrap\": 0,\n      \"status_unknown\": 6,\n      \"sub_status_toxic\": 0,\n      \"sub_status_disposable\": 1,\n      \"sub_status_role_based\": 1,\n      \"sub_status_possible_trap\": 0,\n      \"sub_status_global_suppression\": 14,\n      \"sub_status_timeout_exceeded\": 0,\n      \"sub_status_mail_server_temporary_error\": 0,\n      \"sub_status_mail_server_did_not_respond\": 0,\n      \"sub_status_greylisted\": 6,\n      \"sub_status_antispam_system\": 0,\n      \"sub_status_does_not_accept_mail\": 27,\n      \"sub_status_exception_occurred\": 0,\n      \"sub_status_failed_syntax_check\": 20,\n      \"sub_status_mailbox_not_found\": 12,\n      \"sub_status_unroutable_ip_address\": 0,\n      \"sub_status_possible_typo\": 0,\n      \"sub_status_no_dns_entries\": 10,\n      \"sub_status_role_based_catch_all\": 0,\n      \"sub_status_mailbox_quota_exceeded\": 0,\n      \"sub_status_forcible_disconnect\": 0,\n      \"sub_status_failed_smtp_connection\": 0,\n      \"sub_status_leading_period_removed\": 0,\n      \"sub_status_alias_address\": 2,\n      \"sub_status_mx_forward\": 0,\n      \"sub_status_alternate\": 0,\n      \"sub_status_blocked\": 0,\n      \"sub_status_allowed\": 0,\n      \"start_date\": \"1/1/2023\",\n      \"end_date\": \"1/30/2024\"\n    }"),
        ("fileStatus", "{\n    \"success\": true,\n    \"file_id\": \"aaaaaaaa-zzzz-xxxx-yyyy-5003727fffff\",\n    \"file_name\": \"Your file name.csv\",\n    \"upload_date\": \"2023-04-28T15:25:41Z\",\n    \"file_status\": \"Complete\",\n    \"file_phase_2_status\": \"N/A\",\n    \"complete_percentage\": \"100%\",\n    \"return_url\": \"Your return URL if provided when calling sendfile API\"\n  }"),
        ("listS3files", #"[{"name":"emails.csv","size":1024,"last_modified":"2026-01-01T00:00:00Z"}]"#),
        // Every stored property of the model (the documented examples above
        // leave some out), so the sweep reaches each field.
        ("validate", completeValidateJson),
        ("fileStatus", completeFileStatusJson),
        ("scoringFileStatus", completeFileStatusJson),
    ]
}

private func typedModelFixtures() -> [TypedModelFixture] {
    let decoder = JSONDecoder()
    return [
        TypedModelFixture(name: "ZBValidateResponse", json: completeValidateJson, required: ["address", "status"],
                          decode: { try decoder.decode(ZBValidateResponse.self, from: $0) }),
        TypedModelFixture(name: "ZBValidateBatchResponse",
                          json: #"{"email_batch":[],"errors":[{"error":"Mock error message","email_address":"invalid@example.com"}]}"#,
                          required: [], decode: { try decoder.decode(ZBValidateBatchResponse.self, from: $0) }),
        TypedModelFixture(name: "ZBValidateBatchErrorResponse", json: #"{"error":"Mock error message","email_address":"invalid@example.com"}"#,
                          required: [], decode: { try decoder.decode(ZBValidateBatchErrorResponse.self, from: $0) }),
        TypedModelFixture(name: "ZBCreditsResponse", json: #"{"Credits":"-1"}"#, required: ["Credits"],
                          decode: { try decoder.decode(ZBCreditsResponse.self, from: $0) }),
        TypedModelFixture(name: "ZBSendFileResponse", json: #"{"success":true,"message":"File Accepted","file_name":"Your file name.csv","file_id":"aaaaaaaa-zzzz-xxxx-yyyy-5003727fffff"}"#,
                          required: [], decode: { try decoder.decode(ZBSendFileResponse.self, from: $0) }),
        TypedModelFixture(name: "ZBDeleteFileResponse", json: #"{"success":true,"message":"File Deleted","file_name":"test2","file_id":"b222a0fd-90d5-416c-8f1a-9cc3851fc823"}"#,
                          required: [], decode: { try decoder.decode(ZBDeleteFileResponse.self, from: $0) }),
        TypedModelFixture(name: "ZBFileStatusResponse", json: completeFileStatusJson, required: [],
                          decode: { try decoder.decode(ZBFileStatusResponse.self, from: $0) }),
        TypedModelFixture(name: "ZBEmailFinderResponse",
                          json: #"{"email":"john.doe@example.com","email_confidence":"high","domain":"example.com","company_name":"Example","did_you_mean":"","failure_reason":""}"#,
                          required: [], decode: { try decoder.decode(ZBEmailFinderResponse.self, from: $0) }),
        TypedModelFixture(name: "ZBDomainSearchResponse",
                          json: #"{"domain":"example.com","company_name":"Example","format":"first.last","confidence":"high","did_you_mean":"","failure_reason":"","other_domain_formats":[{"format":"first_last","confidence":"high"}]}"#,
                          required: [], decode: { try decoder.decode(ZBDomainSearchResponse.self, from: $0) }),
        TypedModelFixture(name: "ZBDomainFormat", json: #"{"format":"first_last","confidence":"high"}"#, required: [],
                          decode: { try decoder.decode(ZBDomainFormat.self, from: $0) }),
        TypedModelFixture(name: "ZBActivityDataResponse", json: #"{"found":true,"active_in_days":"180"}"#, required: [],
                          decode: { try decoder.decode(ZBActivityDataResponse.self, from: $0) }),
        TypedModelFixture(name: "ZBScoreEmailResponse", json: #"{"email":"a@example.com","score":10}"#, required: [],
                          decode: { try decoder.decode(ZBScoreEmailResponse.self, from: $0) }),
        TypedModelFixture(name: "ZBDomainDetectedServices", json: #"{"integrations":[{"name":"Stripe","key":"stripe","category":"Developer & Cloud"}],"services":[]}"#, required: [],
                          decode: { try decoder.decode(ZBDomainDetectedServices.self, from: $0) }),
        TypedModelFixture(name: "ZBDetectedService", json: #"{"name":"Zendesk","key":"zendesk","category":"Email & Messaging"}"#, required: [],
                          decode: { try decoder.decode(ZBDetectedService.self, from: $0) }),
        TypedModelFixture(name: "ZBS3ListFileEntry", json: #"{"name":"emails.csv","size":1024,"last_modified":"2026-01-01T00:00:00Z"}"#, required: [],
                          decode: { try decoder.decode(ZBS3ListFileEntry.self, from: $0) }),
    ]
}

final class TransportSafetyTests: XCTestCase {
    private var liveSession: URLSession!
    private var csvPath = ""
    private let download = NSTemporaryDirectory() + "zb-transport-download.csv"
    /// The SMTP password the sweep sends; "|", "/", '"', "+" and "%" give
    /// it distinct percent-encoded and JSON-escaped forms.
    static let smtpPassword = "smtp-pa|ss/wo\"r%d+"

    override func setUp() {
        super.setUp()
        OfflineURLProtocol.enabled = true
        OfflineURLProtocol.records = []
        liveSession = ZeroBounceSDK.urlSession
        ZeroBounceSDK.urlSession = ZeroBounceSDK.makeSession(protocolClasses: [OfflineURLProtocol.self])
        csvPath = NSTemporaryDirectory() + "zb-transport-upload.csv"
        try? "email\na@example.com\n".write(toFile: csvPath, atomically: true, encoding: .utf8)
    }

    override func tearDown() {
        OfflineURLProtocol.enabled = false
        ZeroBounceSDK.urlSession = liveSession
        try? FileManager.default.removeItem(atPath: download)
        super.tearDown()
    }

    private typealias Report = (Error?) -> ()

    /// Set when a call completes with a raw-JSON result (a dictionary, JSON or
    /// a Warmup result) rather than a typed one; the overload the compiler
    /// picks for each call in everyCall decides it, so no list is kept by hand.
    static var rawResultSeen = false

    private func err<T>(_ r: ZeroBounceSDK.ZBResult<T>) -> Error? {
        if case .Failure(let e) = r { return e }
        return nil
    }
    private func err(_ r: ZeroBounceSDK.ZBDictionaryResult) -> Error? {
        TransportSafetyTests.rawResultSeen = true
        if case .Failure(let e) = r { return e }
        return nil
    }
    private func err(_ r: ZeroBounceSDK.ZBJsonResult) -> Error? {
        TransportSafetyTests.rawResultSeen = true
        if case .Failure(let e) = r { return e }
        return nil
    }
    private func err(_ r: ZeroBounceWarmup.ZBWarmupResult) -> Error? {
        TransportSafetyTests.rawResultSeen = true
        if case .Failure(let e) = r { return e }
        return nil
    }
    private func err(_ r: ZeroBounceWarmup.ZBWarmupCsvResult) -> Error? {
        if case .Failure(let e) = r { return e }
        return nil
    }

    /// Every public method that sends a request, with arguments that pass the
    /// local checks, so each one reaches the transport.
    private func everyCall(_ sdk: ZeroBounceSDK, _ warmup: ZeroBounceWarmup) -> [(String, (@escaping Report) -> ())] {
        let csv = Data("email\na@example.com\n".utf8)
        let path = csvPath
        let download = self.download
        var finder = ZBEmailFinderSendFileOptions()
        finder.firstNameColumn = 2
        let job = ZBBulkFileJobOptions(fileName: "f.csv", returnUrl: "https://example.com/done")
        let s3 = ZBValidateS3FileOptions(fileName: "f.csv", returnUrl: "https://example.com/done")
        let score = ZBScoreS3FileOptions(fileName: "f.csv", returnUrl: "https://example.com/done")
        var post = ZBValidateOptions()
        post.usePost = true
        var selfManaged = ZBWarmupAddSendingAccountOptions()
        selfManaged.engagementRuleId = 2
        let start = Date(timeIntervalSince1970: 1_700_000_000)
        return [
            ("validate", { r in sdk.validate(email: "a@example.com") { r(self.err($0)) } }),
            ("validate POST", { r in sdk.validate(email: "a@example.com", options: post) { r(self.err($0)) } }),
            ("validateBatch", { r in sdk.validateBatch(emails: [["email_address": "a@example.com"]]) { r(self.err($0)) } }),
            ("validateBatch options", { r in
                sdk.validateBatch(emails: [["email_address": "a@example.com"]], options: ZBValidateOptions()) { r(self.err($0)) }
            }),
            ("findEmail domain", { r in sdk.findEmail(domain: "example.com", firstName: "Ada") { r(self.err($0)) } }),
            ("findEmail company", { r in sdk.findEmail(companyName: "Example", firstName: "Ada") { r(self.err($0)) } }),
            ("findDomain domain", { r in sdk.findDomain(domain: "example.com") { r(self.err($0)) } }),
            ("findDomain company", { r in sdk.findDomain(companyName: "Example") { r(self.err($0)) } }),
            ("guessFormat", { r in sdk.guessFormat(domain: "example.com") { r(self.err($0)) } }),
            ("getCredits", { r in sdk.getCredits { r(self.err($0)) } }),
            ("getApiUsage", { r in sdk.getApiUsage(startDate: start, endDate: start) { r(self.err($0)) } }),
            ("getActivityData", { r in sdk.getActivityData(email: "a@example.com") { r(self.err($0)) } }),
            ("scoreEmail", { r in sdk.scoreEmail(email: "a@example.com") { r(self.err($0)) } }),
            ("scoreEmailPost", { r in sdk.scoreEmailPost(email: "a@example.com") { r(self.err($0)) } }),
            ("sendEmailFinderFile", { r in sdk.sendEmailFinderFile(filePath: path, domainColumn: 1, options: finder) { r(self.err($0)) } }),
            ("sendEmailFinderFileData", { r in
                sdk.sendEmailFinderFileData(fileData: csv, fileName: "f.csv", domainColumn: 1, options: finder) { r(self.err($0)) }
            }),
            ("emailFinderFileStatus", { r in sdk.emailFinderFileStatus(fileId: "f") { r(self.err($0)) } }),
            ("emailFinderGetFile", { r in sdk.emailFinderGetFile(fileId: "f", downloadPath: download) { r(self.err($0)) } }),
            ("emailFinderDeleteFile", { r in sdk.emailFinderDeleteFile(fileId: "f") { r(self.err($0)) } }),
            ("sendDomainSearchFile", { r in sdk.sendDomainSearchFile(filePath: path, domainColumn: 1) { r(self.err($0)) } }),
            ("sendDomainSearchFileData", { r in
                sdk.sendDomainSearchFileData(fileData: csv, fileName: "f.csv", domainColumn: 1) { r(self.err($0)) }
            }),
            ("domainSearchFileStatus", { r in sdk.domainSearchFileStatus(fileId: "f") { r(self.err($0)) } }),
            ("domainSearchGetFile", { r in sdk.domainSearchGetFile(fileId: "f", downloadPath: download) { r(self.err($0)) } }),
            ("domainSearchDeleteFile", { r in sdk.domainSearchDeleteFile(fileId: "f") { r(self.err($0)) } }),
            ("sendListEvaluatorFile", { r in sdk.sendListEvaluatorFile(filePath: path, emailAddressColumn: 1) { r(self.err($0)) } }),
            ("sendListEvaluatorFileData", { r in
                sdk.sendListEvaluatorFileData(fileData: csv, fileName: "f.csv", emailAddressColumn: 1) { r(self.err($0)) }
            }),
            ("getListEvaluatorResult", { r in sdk.getListEvaluatorResult(fileId: "f") { r(self.err($0)) } }),
            ("sendEvaluatedFile", { r in sdk.sendEvaluatedFile(fileId: "f") { r(self.err($0)) } }),
            ("addFilter", { r in sdk.addFilter(rule: "allow", target: "email", value: "a@example.com") { r(self.err($0)) } }),
            ("listFilters GET", { r in sdk.listFilters { r(self.err($0)) } }),
            ("listFilters POST", { r in sdk.listFilters(usePost: true) { r(self.err($0)) } }),
            ("deleteFilter", { r in sdk.deleteFilter(rule: "allow", target: "email", value: "a@example.com") { r(self.err($0)) } }),
            ("validateS3File", { r in sdk.validateS3File(options: s3) { r(self.err($0)) } }),
            ("scoreS3File", { r in sdk.scoreS3File(options: score) { r(self.err($0)) } }),
            ("exportS3File", { r in sdk.exportS3File(fileId: "f", exportBucket: nil) { r(self.err($0)) } }),
            ("emailFinderS3File", { r in sdk.emailFinderS3File(options: job) { r(self.err($0)) } }),
            ("domainSearchS3File", { r in sdk.domainSearchS3File(options: job) { r(self.err($0)) } }),
            ("validateSFTPFile", { r in sdk.validateSFTPFile(options: job) { r(self.err($0)) } }),
            ("scoreSFTPFile", { r in sdk.scoreSFTPFile(options: job) { r(self.err($0)) } }),
            ("emailFinderSFTPFile", { r in sdk.emailFinderSFTPFile(options: job) { r(self.err($0)) } }),
            ("domainSearchSFTPFile", { r in sdk.domainSearchSFTPFile(options: job) { r(self.err($0)) } }),
            ("exportSFTPFile", { r in sdk.exportSFTPFile(fileId: "f", exportPath: nil) { r(self.err($0)) } }),
            ("getInboxPlacementProviders", { r in sdk.getInboxPlacementProviders { r(self.err($0)) } }),
            ("getInboxPlacementTestTypes", { r in sdk.getInboxPlacementTestTypes { r(self.err($0)) } }),
            ("createInboxPlacementTest", { r in sdk.createInboxPlacementTest(name: "Launch") { r(self.err($0)) } }),
            ("getInboxPlacementTest", { r in sdk.getInboxPlacementTest(testId: "1") { r(self.err($0)) } }),
            ("listInboxPlacementTests", { r in sdk.listInboxPlacementTests { r(self.err($0)) } }),
            ("deleteInboxPlacementTest", { r in sdk.deleteInboxPlacementTest(testId: "1") { r(self.err($0)) } }),
            ("getInboxPlacementWebhook", { r in sdk.getInboxPlacementWebhook { r(self.err($0)) } }),
            ("setInboxPlacementWebhook", { r in sdk.setInboxPlacementWebhook(webhookUrl: "https://example.com/hook") { r(self.err($0)) } }),
            ("listS3files", { r in sdk.listS3files { r(self.err($0)) } }),
            ("fileStatus", { r in sdk.fileStatus(fileId: "f") { r(self.err($0)) } }),
            ("scoringFileStatus", { r in sdk.scoringFileStatus(fileId: "f") { r(self.err($0)) } }),
            ("deleteFile", { r in sdk.deleteFile(fileId: "f") { r(self.err($0)) } }),
            ("scoringDeleteFile", { r in sdk.scoringDeleteFile(fileId: "f") { r(self.err($0)) } }),
            ("sendFile path", { r in sdk.sendFile(filePath: path, emailAddressColumn: 1) { r(self.err($0)) } }),
            ("sendFile data", { r in sdk.sendFile(fileData: csv, fileName: "f.csv", emailAddressColumn: 1) { r(self.err($0)) } }),
            ("scoringSendFile path", { r in sdk.scoringSendFile(filePath: path, emailAddressColumn: 1) { r(self.err($0)) } }),
            ("scoringSendFile data", { r in
                sdk.scoringSendFile(fileData: csv, fileName: "f.csv", emailAddressColumn: 1) { r(self.err($0)) }
            }),
            ("getFile", { r in sdk.getFile(fileId: "f") { r(self.err($0)) } }),
            ("getFile options", { r in sdk.getFile(fileId: "f", options: ZBGetFileOptions()) { r(self.err($0)) } }),
            ("getFileStreaming", { r in sdk.getFileStreaming(fileId: "f", downloadPath: download) { r(self.err($0)) } }),
            ("scoringGetFileStreaming", { r in sdk.scoringGetFileStreaming(fileId: "f", downloadPath: download) { r(self.err($0)) } }),
            ("scoringGetFile", { r in sdk.scoringGetFile(fileId: "f") { r(self.err($0)) } }),
            ("scoringGetFile options", { r in sdk.scoringGetFile(fileId: "f", options: ZBGetFileOptions()) { r(self.err($0)) } }),
            ("warmup listSendingAccounts", { r in warmup.listSendingAccounts { r(self.err($0)) } }),
            ("warmup getSendingAccount", { r in warmup.getSendingAccount(fromAddress: "s@example.com") { r(self.err($0)) } }),
            ("warmup addSendingAccount", { r in
                warmup.addSendingAccount(fromAddress: "s@example.com", onboardingModel: ZeroBounceWarmup.selfManaged, options: selfManaged) { r(self.err($0)) }
            }),
            ("warmup updateSendingAccount", { r in
                warmup.updateSendingAccount(fromAddress: "s@example.com", engagementRuleId: 1, statusId: 4, autoEnable: true) { r(self.err($0)) }
            }),
            ("warmup deleteSendingAccount", { r in warmup.deleteSendingAccount(fromAddress: "s@example.com") { r(self.err($0)) } }),
            ("warmup changeFromAddress", { r in
                warmup.changeFromAddress(oldFromAddress: "old@example.com", newFromAddress: "new@example.com") { r(self.err($0)) }
            }),
            ("warmup listFromAddresses", { r in warmup.listFromAddresses { r(self.err($0)) } }),
            ("warmup getEngagementRules", { r in warmup.getEngagementRules { r(self.err($0)) } }),
            ("warmup setEngagementRule", { r in warmup.setEngagementRule(cFrom: "s@example.com", ruleId: 3) { r(self.err($0)) } }),
            ("warmup getCustomEngagement", { r in warmup.getCustomEngagement(cFrom: "s@example.com") { r(self.err($0)) } }),
            ("warmup createCustomEngagement", { r in
                warmup.createCustomEngagement(cFrom: "s@example.com", replyPct: 10, importantPct: 20, clickPct: 30) { r(self.err($0)) }
            }),
            ("warmup updateCustomEngagement", { r in
                warmup.updateCustomEngagement(cFrom: "s@example.com", replyPct: 10, importantPct: 20, clickPct: 30) { r(self.err($0)) }
            }),
            ("warmup deleteCustomEngagement", { r in
                warmup.deleteCustomEngagement(cFrom: "s@example.com", engagementRuleId: 2) { r(self.err($0)) }
            }),
            ("warmup getSeeds", { r in warmup.getSeeds { r(self.err($0)) } }),
            ("warmup downloadSeeds", { r in warmup.downloadSeeds { r(self.err($0)) } }),
            ("warmup getSeedCount", { r in warmup.getSeedCount { r(self.err($0)) } }),
            ("warmup getProgressToday", { r in warmup.getProgressToday { r(self.err($0)) } }),
            ("warmup getSentToday", { r in warmup.getSentToday { r(self.err($0)) } }),
            ("warmup getEmailsPerDay", { r in warmup.getEmailsPerDay { r(self.err($0)) } }),
            ("warmup getStatistics", { r in warmup.getStatistics(fromAddress: "s@example.com") { r(self.err($0)) } }),
            ("warmup getStatisticsPerDay", { r in
                warmup.getStatisticsPerDay(fromAddress: "s@example.com", startDate: "2026-10-01", endDate: "2026-10-07") { r(self.err($0)) }
            }),
            ("warmup getStatisticsDetailed", { r in warmup.getStatisticsDetailed(cFrom: "s@example.com") { r(self.err($0)) } }),
            ("warmup downloadStatistics", { r in warmup.downloadStatistics(cFrom: "s@example.com") { r(self.err($0)) } }),
            ("warmup getFromAddressStatistics", { r in warmup.getFromAddressStatistics(fromAddress: "s@example.com") { r(self.err($0)) } }),
            ("warmup checkDomainDmarc", { r in warmup.checkDomainDmarc(fromAddress: "s@example.com") { r(self.err($0)) } }),
            ("warmup testSmtpConfiguration", { r in
                warmup.testSmtpConfiguration(fromAddress: "s@example.com", username: "s@example.com", password: TransportSafetyTests.smtpPassword, server: "smtp.example.com", port: 587) { r(self.err($0)) }
            }),
        ]
    }

    private func clients(_ key: String) -> (ZeroBounceSDK, ZeroBounceWarmup) {
        let sdk = ZeroBounceSDK()
        sdk.initialize(apiKey: key)
        let warmup = ZeroBounceWarmup()
        warmup.initialize(apiKey: key)
        return (sdk, warmup)
    }

    /// Runs one call, waits for its completion and returns the error it
    /// reported (nil on success) and the requests it sent.
    private func run(_ name: String, _ call: (@escaping Report) -> ()) -> (Error?, [OfflineRecord]) {
        OfflineURLProtocol.lock.lock()
        OfflineURLProtocol.records = []
        OfflineURLProtocol.lock.unlock()
        var reported: Error?
        let done = expectation(description: name)
        call { error in
            reported = error
            done.fulfill()
        }
        wait(for: [done], timeout: 10)
        OfflineURLProtocol.lock.lock()
        defer { OfflineURLProtocol.lock.unlock() }
        return (reported, OfflineURLProtocol.records)
    }

    private func describe(_ error: Error?) -> String {
        guard let error = error else { return "succeeded" }
        return (error as? LocalizedError)?.errorDescription ?? "\(error)"
    }

    /// A request that gets no answer fails with URLSession's own error, which
    /// quotes the request URL, api_key included, in its user info
    /// (NSErrorFailingURLStringKey, NSErrorFailingURLKey and the underlying
    /// error). No method may hand the key back to the caller that way.
    func testATransportErrorNeverCarriesTheApiKey() {
        // The real transport, not the stub.
        ZeroBounceSDK.urlSession = ZeroBounceSDK.makeSession()
        let key = "transport-secret-key"
        let (sdk, warmup) = clients(key)
        // Nothing listens on port 1, so every connection is refused at once.
        sdk.apiBaseUrl = "http://127.0.0.1:1/v2"
        sdk.bulkApiRootUrl = "http://127.0.0.1:1"
        sdk.bulkApiBaseUrl = "http://127.0.0.1:1/v2"
        sdk.setListEvaluatorBaseUrl("http://127.0.0.1:1/v2/listevaluator")
        sdk.setInboxPlacementBaseUrl("http://127.0.0.1:1/api/ipt")
        warmup.baseUrl = "http://127.0.0.1:1"
        for (name, call) in everyCall(sdk, warmup) {
            let (error, _) = run(name, call)
            guard let error = error else {
                XCTFail("\(name) succeeded without a server")
                continue
            }
            XCTAssertFalse(mentions(error, key), "\(name): \(error)")
        }
        // Still the URLError a caller can switch on, with the URL it failed on.
        let (credits, _) = run("getCredits") { r in sdk.getCredits { r(self.err($0)) } }
        XCTAssertEqual((credits as? URLError)?.code, .cannotConnectToHost)
        XCTAssertEqual((credits as? URLError)?.failingURL?.path, "/v2/getcredits")
    }

    // MARK: Base URLs, multipart fields, download permissions

    private static let dirtyBaseUrls = [
        "https://user:pw@evil.example", "https://evil.example@good.example/v2",
        "https://evil.example\\@good.example", "https://good.example\\v2",
        "https://g\u{F6}\u{F6}d.example/v2", "https://good%2eexample/v2", "https://good.example%2f/v2",
        "https://good.example/v2%2fx", "https://good.example/%5cv2", "https://good.example/a/../b",
        "https://good.example/a/%2e%2E/b", "https://good.example/./v2", "https://good.example/v2/%2e",
        "https://good.\u{200B}example/v2", "https://good.example/v\u{202E}2", "https://good.example/v2\u{FEFF}x",
        "https://good.example/v2\u{3164}", "https://good.example/v 2", "https://good.example/v2\r\nX: y",
        "https://good.example/v\u{0}2", "https://good.example/v2\u{FFFD}", "https://good.example/\u{A0}v2",
        "https://", "https:///v2", "https://:443/v2", "https://[]/v2", "good.example/v2",
        "ftp://good.example/v2", "//good.example/v2", "https:good.example", "https://good.example?x=1",
        "https://good.example#x",
    ]

    func testNormalizedBaseUrlRefusesEveryDirtyForm() {
        for url in TransportSafetyTests.dirtyBaseUrls {
            XCTAssertEqual(ZeroBounceSDK.normalizedBaseUrl(url), ZeroBounceSDK.refusedBaseUrl, url)
        }
        // Clean ones, loopback included, stay.
        for url in ["https://good.example", "https://good.example:8443/v2", "HTTPS://Good.Example/v2",
                    "http://127.0.0.1:8080", "http://localhost/api", "http://[::1]:9/v2",
                    "https://good.example/a%20b/c"] {
            XCTAssertEqual(ZeroBounceSDK.normalizedBaseUrl(url), url, url)
        }
        XCTAssertEqual(ZeroBounceSDK.normalizedBaseUrl("https://good.example/v2///"), "https://good.example/v2")
    }

    func testEverySetterRefusesADirtyBaseUrlAndEveryCallStopsBeforeSending() {
        for url in ["https://user:pw@evil.example/v2", "https://good.example/v2\\x", "https://g\u{F6}\u{F6}d.example",
                    "https://good.example/v2%2f..", "https://good.example/v\u{200B}2", "https://"] {
            let (sdk, warmup) = clients("dirty-url-key")
            sdk.apiBaseUrl = url
            sdk.bulkApiRootUrl = url
            sdk.bulkApiBaseUrl = url
            sdk.setListEvaluatorBaseUrl(url)
            sdk.setInboxPlacementBaseUrl(url)
            warmup.baseUrl = url
            XCTAssertEqual(sdk.apiBaseUrl, ZeroBounceSDK.refusedBaseUrl)
            XCTAssertEqual(sdk.bulkApiRootUrl, ZeroBounceSDK.refusedBaseUrl)
            XCTAssertEqual(sdk.bulkApiBaseUrl, ZeroBounceSDK.refusedBaseUrl)
            XCTAssertEqual(sdk.listEvaluatorBaseUrl, ZeroBounceSDK.refusedBaseUrl)
            XCTAssertEqual(sdk.inboxPlacementBaseUrl, ZeroBounceSDK.refusedBaseUrl)
            XCTAssertEqual(warmup.baseUrl, ZeroBounceSDK.refusedBaseUrl)
            for (name, call) in everyCall(sdk, warmup) {
                let (error, sent) = run(name, call)
                XCTAssertEqual(sent.count, 0, "\(name) sent a request on \(url)")
                XCTAssertNotNil(error, name)
                let text = describe(error)
                XCTAssertTrue(text.contains("https://"), "\(name): \(text)")
                XCTAssertFalse(text.contains("evil") || text.contains("good") || text.contains("dirty-url-key"), "\(name): \(text)")
            }
        }
    }

    func testIsAllowedUrlNeedsAHost() {
        XCTAssertFalse(ZeroBounceSDK.isAllowedURL(URL(string: "https:///v2")!))
        XCTAssertTrue(ZeroBounceSDK.isAllowedURL(URL(string: "https://good.example/v2")!))
        XCTAssertTrue(ZeroBounceSDK.isAllowedURL(URL(string: "http://127.0.0.1:1/v2")!))
    }

    func testMultipartRefusesCrLfNulAndQuotesBeforeSending() {
        let csv = Data("email\na@example.com\n".utf8)
        let bad = ["a\r\nX-Injected: 1", "a\nb", "a\rb", "a\u{0}b"]
        for value in bad {
            XCTAssertThrowsError(try ZBMultiPartRequest.createFileRequestWithData(
                url: "https://good.example/v2/sendfile", parameters: ["return_url": value],
                filePathKey: "file", fileData: csv, fileName: "f.csv"), value)
            XCTAssertThrowsError(try ZBMultiPartRequest.createFileRequestWithData(
                url: "https://good.example/v2/sendfile", parameters: [value: "x"],
                filePathKey: "file", fileData: csv, fileName: "f.csv"), value)
            XCTAssertThrowsError(try ZBMultiPartRequest.createFileRequestWithData(
                url: "https://good.example/v2/sendfile", parameters: nil,
                filePathKey: "file", fileData: csv, fileName: value), value)
            XCTAssertThrowsError(try ZBMultiPartRequest.createFileRequestWithData(
                url: "https://good.example/v2/sendfile", parameters: nil,
                filePathKey: value, fileData: csv, fileName: "f.csv"), value)
        }
        XCTAssertThrowsError(try ZBMultiPartRequest.createFileRequestWithData(
            url: "https://good.example/v2/sendfile", parameters: nil,
            filePathKey: "file", fileData: csv, fileName: "a\"; x=\".csv"))
        // The file-path variant: a quote in the last path component.
        let quoted = NSTemporaryDirectory() + "zb-q\"uote.csv"
        try? csv.write(to: URL(fileURLWithPath: quoted))
        defer { try? FileManager.default.removeItem(atPath: quoted) }
        XCTAssertThrowsError(try ZBMultiPartRequest.createFileRequest(
            url: "https://good.example/v2/sendfile", parameters: nil, filePathKey: "file", paths: [quoted]))
        XCTAssertThrowsError(try ZBMultiPartRequest.createFileRequest(
            url: "https://good.example/v2/sendfile", parameters: ["a": "x\ny"], filePathKey: "file", paths: [csvPath]))
        // A clean upload still builds, with the content type from the extension.
        let ok = try? ZBMultiPartRequest.createFileRequestWithData(
            url: "https://good.example/v2/sendfile", parameters: ["a": "b"],
            filePathKey: "file", fileData: csv, fileName: "f.csv")
        let text = String(data: ok?.httpBody ?? Data(), encoding: .utf8) ?? ""
        XCTAssertTrue(text.contains("filename=\"f.csv\""), text)
        XCTAssertTrue(text.contains("Content-Type: text/csv"), text)
        let noExt = try? ZBMultiPartRequest.createFileRequestWithData(
            url: "https://good.example/v2/sendfile", parameters: nil,
            filePathKey: "file", fileData: csv, fileName: "noextension")
        XCTAssertTrue((String(data: noExt?.httpBody ?? Data(), encoding: .utf8) ?? "").contains("Content-Type: text/csv"))
    }

    func testPublicUploadsRefuseAHeaderInjectionBeforeSending() {
        let (sdk, _) = clients("upload-key")
        let csv = Data("email\na@example.com\n".utf8)
        let calls: [(String, (@escaping Report) -> ())] = [
            ("sendFile returnUrl", { r in sdk.sendFile(fileData: csv, fileName: "f.csv", emailAddressColumn: 1,
                returnUrl: "https://x.example/\r\nX: y") { r(self.err($0)) } }),
            ("sendFile fileName", { r in sdk.sendFile(fileData: csv, fileName: "f\".csv", emailAddressColumn: 1) { r(self.err($0)) } }),
            ("sendFile path", { r in sdk.sendFile(filePath: self.csvPath, emailAddressColumn: 1,
                returnUrl: "a\nb") { r(self.err($0)) } }),
        ]
        for (name, call) in calls {
            let (error, sent) = run(name, call)
            XCTAssertEqual(sent.count, 0, name)
            XCTAssertNotNil(error, name)
            XCTAssertFalse(describe(error).contains("upload-key"), name)
        }
    }

    func testTheTemporaryDownloadFileIsNeverMorePermissiveThanTheTarget() throws {
        let dir = NSTemporaryDirectory() + "zb-perm-\(UUID().uuidString)"
        try FileManager.default.createDirectory(atPath: dir, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(atPath: dir); ZBFileManager.afterTemporaryCreated = nil }
        let target = URL(fileURLWithPath: dir + "/out.csv")
        let source = URL(fileURLWithPath: dir + "/source.tmp")
        func mode(_ url: URL) -> Int {
            ((try? FileManager.default.attributesOfItem(atPath: url.path))?[.posixPermissions] as? NSNumber)?.intValue ?? -1
        }
        for write in 0..<2 {
            try Data("old".utf8).write(to: target)
            try FileManager.default.setAttributes([.posixPermissions: 0o600], ofItemAtPath: target.path)
            var seen: [Int] = []
            var sizes: [Int] = []
            ZBFileManager.afterTemporaryCreated = { temporary in
                seen.append(mode(temporary))
                sizes.append((try? FileManager.default.attributesOfItem(atPath: temporary.path))?[.size] as? Int ?? -1)
            }
            if write == 0 {
                try ZBFileManager.replaceFile(at: target, with: Data("new content".utf8))
            } else {
                try Data("new content".utf8).write(to: source)
                try ZBFileManager.replaceFile(at: target, withContentsOf: source)
                XCTAssertFalse(FileManager.default.fileExists(atPath: source.path))
            }
            XCTAssertEqual(seen, [0o600], "variant \(write)")
            XCTAssertEqual(sizes, [0], "variant \(write): no data before the mode is set")
            XCTAssertEqual(mode(target), 0o600)
            XCTAssertEqual(try String(contentsOf: target), "new content")
        }
        // No existing target: the default creation mode (0666 minus the umask).
        let fresh = URL(fileURLWithPath: dir + "/fresh.csv")
        var freshMode = -1
        ZBFileManager.afterTemporaryCreated = { freshMode = mode($0) }
        try ZBFileManager.replaceFile(at: fresh, with: Data("x".utf8))
        XCTAssertEqual(freshMode, mode(fresh))
        XCTAssertEqual(freshMode & 0o111, 0)
        // A 0640 target keeps 0640, never wider while writing.
        let wide = URL(fileURLWithPath: dir + "/wide.csv")
        try Data("old".utf8).write(to: wide)
        try FileManager.default.setAttributes([.posixPermissions: 0o640], ofItemAtPath: wide.path)
        var wideMode = -1
        ZBFileManager.afterTemporaryCreated = { wideMode = mode($0) }
        try ZBFileManager.replaceFile(at: wide, with: Data("y".utf8))
        XCTAssertEqual(wideMode, 0o640)
        XCTAssertEqual(mode(wide), 0o640)
    }

    func testAWarmupTransportErrorIsTheUrlErrorNotDecodeErrorText() {
        ZeroBounceSDK.urlSession = ZeroBounceSDK.makeSession()
        let (_, warmup) = clients("warm-transport-key")
        warmup.baseUrl = "http://127.0.0.1:1"
        let (error, _) = run("getSeeds") { r in warmup.getSeeds { r(self.err($0)) } }
        XCTAssertEqual((error as? URLError)?.code, .cannotConnectToHost, "\(String(describing: error))")
        XCTAssertFalse(mentions(error as Any, "warm-transport-key"))
        let (csvError, _) = run("downloadSeeds") { r in warmup.downloadSeeds { r(self.err($0)) } }
        XCTAssertEqual((csvError as? URLError)?.code, .cannotConnectToHost)
    }

    private func mentions(_ value: Any, _ key: String) -> Bool {
        if let error = value as? NSError {
            return "\(error)".contains(key) || error.localizedDescription.contains(key)
                || error.userInfo.values.contains { mentions($0, key) }
        }
        if let list = value as? [Any] {
            return list.contains { mentions($0, key) }
        }
        return "\(value)".contains(key)
    }

    /// The sweep covers every public request method. The methods are read
    /// from the SDK's sources, so one added later without an entry in
    /// `everyCall` (or a new overload of one already there) fails here.
    /// An entry is named after the method it calls ("warmup " in front for
    /// `ZeroBounceWarmup`), with a word after it to tell overloads apart.
    func testTheSweepCoversEveryPublicRequestMethod() throws {
        let (sdk, warmup) = clients("count-key")
        let declared = try publicRequestMethodsInSources()
        // A scan that finds nothing must not pass: there are 64 + 26 today.
        XCTAssertGreaterThanOrEqual(declared.values.reduce(0, +), 64 + 26, "\(declared)")
        var swept: [String: Int] = [:]
        for (label, _) in everyCall(sdk, warmup) {
            let words = label.split(separator: " ")
            let name = words.first == "warmup" && words.count > 1 ? words[1] : words[0]
            swept[String(name), default: 0] += 1
        }
        for (name, overloads) in declared.sorted(by: { $0.key < $1.key }) {
            XCTAssertGreaterThanOrEqual(
                swept[name] ?? 0, overloads,
                "\(name) has \(overloads) public overload(s) and \(swept[name] ?? 0) entries in everyCall"
            )
        }
        for name in swept.keys.sorted() where declared[name] == nil {
            XCTFail("everyCall entry \(name) is not a public request method")
        }
    }

    /// Plain http to a real host is refused by every method before anything
    /// is sent, with a message that says why. Loopback stays allowed for
    /// tests; see `isAllowedURL`.
    func testEveryPublicMethodRefusesPlainHttp() {
        let (sdk, warmup) = clients("http-key")
        sdk.apiBaseUrl = "http://api.zerobounce.net/v2"
        sdk.bulkApiRootUrl = "http://bulkapi.zerobounce.net"
        sdk.bulkApiBaseUrl = "http://bulkapi.zerobounce.net/v2"
        sdk.setListEvaluatorBaseUrl("http://bulkapi.zerobounce.net/v2/listevaluator")
        sdk.setInboxPlacementBaseUrl("http://bulkapi.zerobounce.net/api/ipt")
        warmup.baseUrl = "http://warmup-api.zerobounce.net"
        for (name, call) in everyCall(sdk, warmup) {
            let (error, sent) = run(name, call)
            XCTAssertEqual(sent.count, 0, "\(name) sent a request over plain http")
            XCTAssertTrue(describe(error).contains("https://"), "\(name): \(describe(error))")
        }
    }

    /// A redirect could carry the key to another host. Every method stops at
    /// the 302 and reports it with its status.
    func testEveryPublicMethodRefusesARedirect() {
        let (sdk, warmup) = clients("redirect-key")
        for (name, call) in everyCall(sdk, warmup) {
            let (error, sent) = run(name, call)
            XCTAssertEqual(sent.count, 1, "\(name) followed the redirect: \(sent.map { $0.host + $0.path })")
            XCTAssertFalse(sent.contains { $0.path.hasPrefix("/followed") }, name)
            XCTAssertEqual((error as? ZBError)?.statusCode, 302, "\(name): \(describe(error))")
        }
    }

    /// Every request carries the SDK's timeout, not URLRequest's default.
    func testEveryPublicMethodSetsTheRequestTimeout() {
        // "success-false" makes every answer an error, so the downloads write
        // no file.
        let (sdk, warmup) = clients("success-false-timeout")
        for (name, call) in everyCall(sdk, warmup) {
            let (_, sent) = run(name, call)
            XCTAssertEqual(sent.count, 1, name)
            XCTAssertEqual(sent.first?.timeout, ZeroBounceSDK.requestTimeout, name)
        }
        XCTAssertEqual(ZeroBounceSDK.requestTimeout, 120)
        XCTAssertEqual(ZeroBounceSDK.makeSession().configuration.timeoutIntervalForRequest, 120)
    }

    /// Every base URL can be set; a trailing slash on any of them must not
    /// put "//" into the request path.
    func testBaseUrlsWithATrailingSlash() {
        let (sdk, warmup) = clients("success-false-slash")
        sdk.apiBaseUrl = "https://api.zerobounce.net/v2/"
        sdk.bulkApiRootUrl = "https://bulkapi.zerobounce.net/"
        sdk.bulkApiBaseUrl = "https://bulkapi.zerobounce.net/v2//"
        sdk.setListEvaluatorBaseUrl("https://bulkapi.zerobounce.net/v2/listevaluator/")
        sdk.setInboxPlacementBaseUrl("https://bulkapi.zerobounce.net/api/ipt/")
        warmup.baseUrl = "https://warmup-api.zerobounce.net/"
        for (name, call) in everyCall(sdk, warmup) {
            let (_, sent) = run(name, call)
            XCTAssertEqual(sent.count, 1, name)
            XCTAssertFalse(sent.first?.rawPath.contains("//") ?? true, "\(name): \(sent.first?.rawPath ?? "")")
        }
    }

    /// getfile answers with a file or not at all. A JSON body, whatever its
    /// keys and content type, is an error that keeps the HTTP status.
    func testGetFileJsonBodyIsAnErrorWithItsStatus() {
        for key in ["getfile-message-key", "getfile-Message-key"] {
            let (sdk, _) = clients(key)
            let calls: [(String, (@escaping Report) -> ())] = [
                ("getFile", { r in sdk.getFile(fileId: "f") { r(self.err($0)) } }),
                ("scoringGetFile", { r in sdk.scoringGetFile(fileId: "f") { r(self.err($0)) } }),
                ("getFileStreaming", { r in sdk.getFileStreaming(fileId: "f", downloadPath: self.download) { r(self.err($0)) } }),
                ("emailFinderGetFile", { r in sdk.emailFinderGetFile(fileId: "f", downloadPath: self.download) { r(self.err($0)) } }),
                ("domainSearchGetFile", { r in sdk.domainSearchGetFile(fileId: "f", downloadPath: self.download) { r(self.err($0)) } }),
            ]
            for (name, call) in calls {
                try? FileManager.default.removeItem(atPath: download)
                let (error, _) = run(name, call)
                XCTAssertEqual((error as? ZBError)?.statusCode, 200, "\(key) \(name): \(describe(error))")
                XCTAssertTrue(describe(error).contains("still processing"), "\(key) \(name): \(describe(error))")
                XCTAssertFalse(FileManager.default.fileExists(atPath: download), "\(key) \(name) saved the error as a file")
            }
        }
    }

    /// A dirty key given to a client that already has one must not leave the
    /// old key in place: the caller is told, and nothing is sent with either.
    func testReinitializingWithADirtyKeyDoesNotKeepThePreviousKey() {
        let sdk = ZeroBounceSDK()
        XCTAssertTrue(sdk.initialize(apiKey: "first-key"))
        XCTAssertFalse(sdk.initialize(apiKey: " second-key\n"))
        let (error, sent) = run("getCredits") { r in sdk.getCredits { r(self.err($0)) } }
        XCTAssertEqual(sent.count, 0, "sent with key \(sent.first?.apiKey ?? "")")
        if case .notInitialized? = error as? ZBError {} else {
            XCTFail("expected notInitialized, got \(describe(error))")
        }

        let warmup = ZeroBounceWarmup()
        XCTAssertTrue(warmup.initialize(apiKey: "first-warm"))
        XCTAssertFalse(warmup.initialize(apiKey: "second-warm\t"))
        let (warmError, warmSent) = run("getSeeds") { r in warmup.getSeeds { r(self.err($0)) } }
        XCTAssertEqual(warmSent.count, 0, "sent with key \(warmSent.first?.apiKey ?? "")")
        XCTAssertTrue(describe(warmError).contains("not initialized"), describe(warmError))
    }
}

/// Parity with the other SDKs (standard §3): API errors carry their HTTP
/// status, the greylist Message is a result, the key stays out of reflection,
/// and the guards below each have a test that fails without them.
extension TransportSafetyTests {
    /// `"success": false` on an HTTP 200 is an error, with that status, on
    /// every `ZeroBounceSDK` request method.
    func testSuccessFalseIsAnErrorWithItsStatusOnEveryCall() {
        let (sdk, warmup) = clients("success-false-sweep")
        let calls = everyCall(sdk, warmup).filter { !$0.0.hasPrefix("warmup ") }
        // That everyCall reaches every public request method is checked
        // against the sources by testTheSweepCoversEveryPublicRequestMethod.
        XCTAssertGreaterThanOrEqual(calls.count, 64)
        for (name, call) in calls {
            try? FileManager.default.removeItem(atPath: download)
            let (error, sent) = run(name, call)
            XCTAssertEqual(sent.count, 1, name)
            XCTAssertEqual((error as? ZBError)?.statusCode, 200, "\(name): \(describe(error))")
            XCTAssertTrue(describe(error).contains("File cannot be found."), "\(name): \(describe(error))")
            XCTAssertFalse(FileManager.default.fileExists(atPath: download), "\(name) saved the error as a file")
        }
    }

    /// A non-2xx answer to a streaming download is an error with its status,
    /// and nothing is saved, whatever the body looks like.
    func testStreamingDownloadNon2xxIsAnErrorWithItsStatus() {
        // A 400 with a plain-text body: neither JSON nor HTML.
        let (sdk, _) = clients("double-error-streaming")
        let calls: [(String, (@escaping Report) -> ())] = [
            ("getFileStreaming", { r in sdk.getFileStreaming(fileId: "f", downloadPath: self.download) { r(self.err($0)) } }),
            ("scoringGetFileStreaming", { r in
                sdk.scoringGetFileStreaming(fileId: "f", downloadPath: self.download) { r(self.err($0)) }
            }),
        ]
        for (name, call) in calls {
            try? FileManager.default.removeItem(atPath: download)
            let (error, _) = run(name, call)
            XCTAssertEqual((error as? ZBError)?.statusCode, 400, "\(name): \(describe(error))")
            XCTAssertTrue(describe(error).contains("api_key is invalid"), "\(name): \(describe(error))")
            XCTAssertFalse(FileManager.default.fileExists(atPath: download), "\(name) saved the error as a file")
        }
    }

    /// URLSession nests the request URL in the underlying error as well, and
    /// may list several underlying errors. The key is masked at every depth.
    func testRedactionReachesNestedUnderlyingErrors() {
        let key = "nested-secret-key"
        // NSErrorFailingURLStringKey, which Mac Catalyst does not declare.
        let failingURLString = "NSErrorFailingURLStringKey"
        let url = "https://api.zerobounce.net/v2/getcredits?api_key=\(key)"
        let innermost = NSError(domain: "kCFErrorDomainCFNetwork", code: -1004, userInfo: [
            failingURLString: url,
            NSURLErrorFailingURLErrorKey: URL(string: url)!,
        ])
        let underlying = NSError(domain: "kCFErrorDomainCFNetwork", code: -1004, userInfo: [
            failingURLString: url,
            NSUnderlyingErrorKey: innermost,
        ])
        let error = NSError(domain: NSURLErrorDomain, code: URLError.cannotConnectToHost.rawValue, userInfo: [
            failingURLString: url,
            NSURLErrorFailingURLErrorKey: URL(string: url)!,
            NSUnderlyingErrorKey: underlying,
            "NSMultipleUnderlyingErrorsKey": [underlying],
        ])
        let redacted = ZeroBounceSDK.redactingApiKey(key, in: error)
        XCTAssertFalse(mentionsKey(redacted, key), "\(redacted)")
        let nested = (redacted as NSError).userInfo[NSUnderlyingErrorKey] as? NSError
        XCTAssertEqual(nested?.code, -1004)
        XCTAssertEqual(nested?.userInfo[failingURLString] as? String,
                       "https://api.zerobounce.net/v2/getcredits?api_key=***")
        XCTAssertEqual((redacted as? URLError)?.code, .cannotConnectToHost)
    }

    private func mentionsKey(_ value: Any, _ key: String) -> Bool {
        if let error = value as? NSError {
            return "\(error)".contains(key) || error.userInfo.values.contains { mentionsKey($0, key) }
        }
        if let list = value as? [Any] { return list.contains { mentionsKey($0, key) } }
        return "\(value)".contains(key)
    }

    /// Every error the API reports carries its HTTP status: the dead-key
    /// bodies on an HTTP 200, and the batch-wide "all" error.
    func testApiErrorsOnA200CarryTheStatus() {
        let (sdk, _) = clients("dead-key-status")
        let start = Date(timeIntervalSince1970: 0)
        let calls: [(String, (@escaping Report) -> ())] = [
            ("validate", { r in sdk.validate(email: "a@example.com") { r(self.err($0)) } }),
            ("getActivityData", { r in sdk.getActivityData(email: "a@example.com") { r(self.err($0)) } }),
            ("getApiUsage", { r in sdk.getApiUsage(startDate: start, endDate: start) { r(self.err($0)) } }),
            ("findEmail", { r in sdk.findEmail(domain: "example.com", firstName: "Ada") { r(self.err($0)) } }),
            ("findDomain", { r in sdk.findDomain(domain: "example.com") { r(self.err($0)) } }),
            ("guessFormat", { r in sdk.guessFormat(domain: "example.com") { r(self.err($0)) } }),
            ("addFilter", { r in sdk.addFilter(rule: "allow", target: "email", value: "a@example.com") { r(self.err($0)) } }),
            ("deleteFilter", { r in sdk.deleteFilter(rule: "allow", target: "email", value: "a@example.com") { r(self.err($0)) } }),
            ("listFilters GET", { r in sdk.listFilters { r(self.err($0)) } }),
            ("listFilters POST", { r in sdk.listFilters(usePost: true) { r(self.err($0)) } }),
        ]
        for (name, call) in calls {
            let (error, _) = run(name, call)
            XCTAssertEqual((error as? ZBError)?.statusCode, 200, "\(name): \(describe(error))")
            XCTAssertTrue(describe(error).contains("Invalid API key"), "\(name): \(describe(error))")
        }

        let (batch, _) = clients("batch-account-status")
        let (error, _) = run("validateBatch") { r in
            batch.validateBatch(emails: [["email_address": "a@example.com"]]) { r(self.err($0)) }
        }
        XCTAssertEqual((error as? ZBError)?.statusCode, 200, describe(error))
        XCTAssertTrue(describe(error).contains("ran out of credits"), describe(error))
    }

    /// LIVE: a repeated greylisted validate answers a bare
    /// {"Message": "Greylist validation still in progress..."}. That is a
    /// result whose text is on `message`, not an error.
    func testValidateGreylistMessageIsAResult() {
        let (sdk, _) = clients("greylist-key")
        var post = ZBValidateOptions()
        post.usePost = true
        for options in [nil, post] as [ZBValidateOptions?] {
            var response: ZBValidateResponse?
            let (error, sent) = run("validate") { r in
                sdk.validate(email: "grey@example.com", options: options) { result in
                    if case .Success(let value) = result { response = value }
                    r(self.err(result))
                }
            }
            XCTAssertEqual(sent.count, 1)
            XCTAssertNil(error, describe(error))
            XCTAssertEqual(response?.message, "Greylist validation still in progress, please try again later.")
            XCTAssertNil(response?.status)
            XCTAssertNil(response?.processedAt)
        }
    }

    /// `dump`, `Mirror` and `String(reflecting:)` must not show the key.
    func testReflectionNeverShowsTheApiKey() {
        let key = "reflected-secret-key"
        let (sdk, warmup) = clients(key)
        // Reach the lazily created helper too, which holds the client.
        _ = run("findEmail S3") { r in
            sdk.emailFinderS3File(options: ZBBulkFileJobOptions(fileName: "f.csv", returnUrl: "https://example.com")) { r(self.err($0)) }
        }
        for subject in [sdk as Any, warmup as Any] {
            var dumped = ""
            dump(subject, to: &dumped)
            XCTAssertFalse(dumped.contains(key), dumped)
            XCTAssertFalse(String(reflecting: subject).contains(key))
            XCTAssertFalse("\(subject)".contains(key))
            let children = Mirror(reflecting: subject).children.map { "\($0.label ?? ""): \($0.value)" }
            XCTAssertFalse(children.joined(separator: "\n").contains(key), "\(children)")
            XCTAssertTrue(dumped.contains("apiKey"), dumped)
        }
        // The key is still in use.
        let (_, sent) = run("getCredits") { r in sdk.getCredits { r(self.err($0)) } }
        XCTAssertEqual(sent.first?.apiKey, key)
    }
}

/// A loopback HTTP/1.1 server on a real socket. Every request gets a 200 whose
/// Content-Length promises 1000 bytes more than the body it sends, and then
/// the connection closes: a body cut short, the way a dropped connection
/// looks to the client.
final class CutShortServer {
    let port: UInt16
    private let listener: Int32

    init() throws {
        listener = socket(AF_INET, SOCK_STREAM, 0)
        var yes: Int32 = 1
        setsockopt(listener, SOL_SOCKET, SO_REUSEADDR, &yes, socklen_t(MemoryLayout<Int32>.size))
        var address = sockaddr_in()
        address.sin_len = UInt8(MemoryLayout<sockaddr_in>.size)
        address.sin_family = sa_family_t(AF_INET)
        address.sin_port = 0
        address.sin_addr.s_addr = inet_addr("127.0.0.1")
        let fd = listener
        let bound = withUnsafePointer(to: &address) {
            $0.withMemoryRebound(to: sockaddr.self, capacity: 1) {
                bind(fd, $0, socklen_t(MemoryLayout<sockaddr_in>.size))
            }
        }
        guard listener >= 0, bound == 0, listen(listener, 64) == 0 else {
            close(listener)
            throw NSError(domain: "CutShortServer", code: Int(errno))
        }
        var length = socklen_t(MemoryLayout<sockaddr_in>.size)
        _ = withUnsafeMutablePointer(to: &address) {
            $0.withMemoryRebound(to: sockaddr.self, capacity: 1) { getsockname(fd, $0, &length) }
        }
        port = UInt16(bigEndian: address.sin_port)
        Thread.detachNewThread {
            while true {
                let client = accept(fd, nil, nil)
                if client < 0 { return }
                Thread.detachNewThread { CutShortServer.serve(client) }
            }
        }
    }

    func stop() {
        shutdown(listener, SHUT_RDWR)
        close(listener)
    }

    private static func serve(_ client: Int32) {
        defer { close(client) }
        var noSigPipe: Int32 = 1
        setsockopt(client, SOL_SOCKET, SO_NOSIGPIPE, &noSigPipe, socklen_t(MemoryLayout<Int32>.size))
        let separator = Data("\r\n\r\n".utf8)
        var data = Data()
        var buffer = [UInt8](repeating: 0, count: 65536)
        while data.range(of: separator) == nil {
            let count = recv(client, &buffer, buffer.count, 0)
            if count <= 0 { return }
            data.append(buffer, count: count)
        }
        let end = data.range(of: separator)!
        let head = String(decoding: data[..<end.lowerBound], as: UTF8.self)
        var expected = 0
        for line in head.components(separatedBy: "\r\n").dropFirst()
        where line.lowercased().hasPrefix("content-length:") {
            expected = Int(line.dropFirst(15).trimmingCharacters(in: .whitespaces)) ?? 0
        }
        // Read the whole request body before answering.
        var received = data.count - end.upperBound
        while received < expected {
            let count = recv(client, &buffer, buffer.count, 0)
            if count <= 0 { break }
            received += count
        }
        let path = head.split(separator: " ").dropFirst().first.map(String.init) ?? ""
        let (type, body) = answer(path)
        var out = Data(("HTTP/1.1 200 OK\r\nContent-Type: \(type)\r\n"
            + "Content-Length: \(body.count + 1000)\r\nConnection: close\r\n\r\n").utf8)
        out.append(body)
        var sent = 0
        while sent < out.count {
            let count = out.withUnsafeBytes { Darwin.send(client, $0.baseAddress! + sent, out.count - sent, 0) }
            if count <= 0 { return }
            sent += count
        }
    }

    /// What each call would accept as a success, had it all arrived.
    static func answer(_ path: String) -> (String, Data) {
        if path.contains("getfile") || path.contains("download") {
            return ("text/csv", Data("email\na@example.com\n".utf8))
        }
        if path.contains("getcredits") { return ("application/json", Data(#"{"Credits":"7"}"#.utf8)) }
        if path.contains("seed-count") { return ("application/json", Data("42".utf8)) }
        let json = #"{"success":true,"ok":true,"message":"ok","file_id":"f","file_name":"f.csv","#
            + #""address":"a@example.com","email":"a@example.com","domain":"example.com","status":"valid","#
            + #""processed_at":"2010-01-01","email_batch":[],"errors":[]}"#
        return ("application/json", Data(json.utf8))
    }
}

/// Round 6 (2026-11-12 audit): the key quoted back in an error body, and a
/// body cut short on a 200, over the complete sweep.
extension TransportSafetyTests {
    /// The forms a key can take in a body: as sent, percent-encoded in a
    /// URL, and JSON-escaped.
    private func keyForms(_ key: String) -> [String] {
        var strict = CharacterSet.alphanumerics
        strict.insert(charactersIn: "-._~")
        return Array(Set([
            key,
            key.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? key,
            key.addingPercentEncoding(withAllowedCharacters: strict) ?? key,
            key.replacingOccurrences(of: "/", with: "\\/"),
        ] + jsonEscapedEchoes(key) + urlEncodedEchoes(key)))
    }

    private func leaks(_ error: Error, _ key: String) -> String? {
        var texts = ["\(error)", String(reflecting: error), error.localizedDescription, describe(error)]
        var dumped = ""
        dump(error, to: &dumped)
        texts.append(dumped)
        if let zb = error as? ZBError {
            switch zb {
            case .httpError(let message, _): texts.append(message)
            case .decodeError(let messages): texts.append(contentsOf: messages)
            case .saveFileError(let message): texts.append(message)
            default: break
            }
        }
        for form in keyForms(key) {
            if let text = texts.first(where: { $0.contains(form) }) { return "\(form) in \(text)" }
            if mentions(error, form) { return "\(form) in the user info of \(error as NSError)" }
        }
        return nil
    }

    /// A body that quotes the key never hands it back in an error, whatever
    /// the status and shape, on every public request method. The key has a
    /// "|" and "%" (percent-encoded in a URL) and a "/", '"' and "+" (escaped
    /// in JSON, "+" by .NET) so each of its forms can be told apart. The
    /// escaped-only echo quotes the SMTP password of testSmtpConfiguration
    /// too.
    func testAnErrorBuiltFromTheBodyNeverCarriesTheApiKey() {
        let modes = ["echo-200-error-", "echo-200-success-false-", "echo-400-text-", "echo-400-json-",
                     "echo-400-escaped-"]
        var failures = 0
        for mode in modes {
            let key = mode + "se|cr/et\"K%e+y"
            let (sdk, warmup) = clients(key)
            for (name, call) in everyCall(sdk, warmup) {
                try? FileManager.default.removeItem(atPath: download)
                let (error, sent) = run("\(mode)\(name)", call)
                XCTAssertEqual(sent.count, 1, "\(mode) \(name)")
                // The Warmup API reports its errors by status only, so a 200
                // body is its result there; only its CSV downloads refuse JSON.
                let mustFail = mode.hasPrefix("echo-400-") || !name.hasPrefix("warmup ") || name.contains("download")
                guard let error = error else {
                    if mustFail { XCTFail("\(mode) \(name) succeeded") }
                    continue
                }
                failures += 1
                if let leak = leaks(error, key) {
                    XCTFail("\(mode) \(name): \(leak)")
                }
                if let leak = leaks(error, TransportSafetyTests.smtpPassword) {
                    XCTFail("\(mode) \(name) leaked the SMTP password: \(leak)")
                }
                if mode.hasPrefix("echo-400-") {
                    XCTAssertEqual((error as? ZBError)?.statusCode, 400, "\(mode) \(name): \(describe(error))")
                }
                XCTAssertFalse(FileManager.default.fileExists(atPath: download), "\(mode) \(name) saved the error as a file")
            }
        }
        XCTAssertGreaterThanOrEqual(failures, 5 * 64 + 3 * 26 + 2 * 2)
    }

    /// Warmup answers that are neither its JSON nor a CSV file: a 200 in
    /// plain text and a 200 HTML page (as text/html, and served as text/csv),
    /// each quoting the Warmup key and the request with the SMTP password.
    /// Every Warmup call fails on them, the CSV downloads included, with
    /// neither secret in any part of the error. A plain-text 200 to a CSV
    /// download is the file itself, so it is the one success.
    func testAWarmupErrorNeverCarriesTheKeyOrTheSmtpPassword() {
        let modes = ["warm-echo-text-", "warm-echo-html-", "warm-echo-htmlcsv-"]
        var checked = 0
        for mode in modes {
            let key = mode + "se|cr/et\"K%e+y"
            let (sdk, warmup) = clients(key)
            let calls = everyCall(sdk, warmup).filter { $0.0.hasPrefix("warmup ") }
            XCTAssertGreaterThanOrEqual(calls.count, 26)
            for (name, call) in calls {
                let (error, sent) = run("\(mode)\(name)", call)
                XCTAssertEqual(sent.count, 1, "\(mode) \(name)")
                if name.contains("download") && mode == "warm-echo-text-" {
                    XCTAssertNil(error, "\(mode) \(name): \(describe(error))")
                    continue
                }
                guard let error = error else {
                    XCTFail("\(mode) \(name) succeeded")
                    continue
                }
                checked += 1
                if let leak = leaks(error, key) {
                    XCTFail("\(mode) \(name): \(leak)")
                }
                if let leak = leaks(error, TransportSafetyTests.smtpPassword) {
                    XCTFail("\(mode) \(name) leaked the SMTP password: \(leak)")
                }
                if name.contains("download") {
                    XCTAssertEqual((error as? ZBError)?.statusCode, 200, "\(mode) \(name): \(describe(error))")
                }
            }
        }
        XCTAssertGreaterThanOrEqual(checked, 3 * 26 - 2)
    }

    /// The Warmup CSV downloads hand back a file or an error: an HTML page
    /// (by content type, or served as text/csv), a JSON body and an empty
    /// body are all errors with their status 200, never CSV text.
    func testAWarmupCsvDownloadRefusesAnythingButCsv() {
        let keys = ["html-200-warm", "warm-echo-htmlcsv-key", "warm-json-download", "empty-warm",
                    "warm-csv-empty", "warm-csv-blank"]
        for key in keys {
            let (sdk, warmup) = clients(key)
            let downloads = everyCall(sdk, warmup).filter { $0.0.hasPrefix("warmup download") }
            XCTAssertEqual(downloads.count, 2)
            for (name, call) in downloads {
                let (error, _) = run("\(key) \(name)", call)
                guard let error = error else {
                    XCTFail("\(key) \(name) returned the body as CSV")
                    continue
                }
                XCTAssertEqual((error as? ZBError)?.statusCode, 200, "\(key) \(name): \(describe(error))")
            }
        }
    }

    /// Every download (getfile and its streaming, scoring, email finder and
    /// domain search forms, and the Warmup CSV downloads) refuses a 200 that
    /// is an HTML page by content type alone (no tags in the body), JSON by
    /// content type alone, and a JSON array by body alone: each is an error
    /// with status 200, and no file is written.
    func testEveryDownloadRefusesHtmlOrJsonByContentTypeOrBody() {
        let keys = ["dl-html-bare-key", "dl-html-plain-key", "dl-html-json-key", "dl-json-array-key", "dl-json-type-key",
                    "dl-json-csv-key"]
        for key in keys {
            let (sdk, warmup) = clients(key)
            let downloads = everyCall(sdk, warmup).filter {
                $0.0.lowercased().contains("getfile") || $0.0.hasPrefix("warmup download")
            }
            XCTAssertEqual(downloads.count, 10, downloads.map { $0.0 }.joined(separator: ", "))
            for (name, call) in downloads {
                try? FileManager.default.removeItem(atPath: download)
                let (error, sent) = run("\(key) \(name)", call)
                XCTAssertEqual(sent.count, 1, "\(key) \(name)")
                guard let error = error else {
                    XCTFail("\(key) \(name) took the body for a file")
                    continue
                }
                XCTAssertEqual((error as? ZBError)?.statusCode, 200, "\(key) \(name): \(describe(error))")
                XCTAssertFalse(FileManager.default.fileExists(atPath: download), "\(key) \(name) saved the body as a file")
            }
        }
    }

    /// A 200 whose body stops short of its Content-Length is a transport
    /// error on every public request method (GET, POST, PUT, DELETE, uploads,
    /// downloads, Warmup), never a success with the part that arrived, and no
    /// file is left behind. A real socket, since URLSession's own length check
    /// is what differs between methods.
    func testABodyCutShortIsATransportErrorOnEveryCall() throws {
        let server = try CutShortServer()
        defer { server.stop() }
        ZeroBounceSDK.urlSession = ZeroBounceSDK.makeSession()
        let (sdk, warmup) = clients("cut-short-key")
        let base = "http://127.0.0.1:\(server.port)"
        sdk.apiBaseUrl = base + "/v2"
        sdk.bulkApiRootUrl = base
        sdk.bulkApiBaseUrl = base + "/v2"
        sdk.setListEvaluatorBaseUrl(base + "/v2/listevaluator")
        sdk.setInboxPlacementBaseUrl(base + "/api/ipt")
        warmup.baseUrl = base
        let calls = everyCall(sdk, warmup)
        XCTAssertGreaterThanOrEqual(calls.count, 64 + 26)
        for (name, call) in calls {
            try? FileManager.default.removeItem(atPath: download)
            let (error, _) = run(name, call)
            guard let error = error else {
                XCTFail("\(name) succeeded with a body cut short")
                continue
            }
            // The transport error a caller can switch on; Warmup reports its
            // transport errors by their description.
            if name.hasPrefix("warmup ") {
                XCTAssertTrue(describe(error).lowercased().contains("network connection was lost"), "\(name): \(error)")
            } else {
                XCTAssertEqual((error as? URLError)?.code, .networkConnectionLost, "\(name): \(error)")
            }
            XCTAssertNil(leaks(error, "cut-short-key"), "\(name): \(error)")
            XCTAssertFalse(FileManager.default.fileExists(atPath: download), "\(name) kept a partial file")
        }
    }
}

/// Round 10 (2026-11-12 audit): a failed download write, an HTML content
/// type on a JSON call, and the URL-encoded forms of a secret.
extension TransportSafetyTests {
    /// Runs `body` with regular-file writes limited to `bytes` (RLIMIT_FSIZE),
    /// SIGXFSZ ignored so a write past the limit fails with EFBIG instead of
    /// ending the process.
    private func withFileSizeLimit(_ bytes: rlim_t, _ body: () -> Void) {
        var previous = rlimit()
        getrlimit(RLIMIT_FSIZE, &previous)
        let handler = signal(SIGXFSZ, SIG_IGN)
        var limited = previous
        limited.rlim_cur = bytes
        setrlimit(RLIMIT_FSIZE, &limited)
        defer {
            setrlimit(RLIMIT_FSIZE, &previous)
            signal(SIGXFSZ, handler)
        }
        body()
    }

    /// A download whose write to disk fails (the file is larger than the
    /// process may write) leaves the file already at the target as it was,
    /// and no partial or temporary file beside it, on every download that
    /// saves to a path: getFile and scoringGetFile (under their saved-files
    /// folder), the streaming downloads, and the email finder and domain
    /// search downloads. Without the limit, the same download replaces the
    /// old file.
    func testAFailedDownloadWriteKeepsTheExistingFile() throws {
        let (sdk, _) = clients("big-file-key")
        let dir = NSTemporaryDirectory() + "zb-d4-\(UUID().uuidString)/"
        try FileManager.default.createDirectory(atPath: dir, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(atPath: dir) }
        let target = dir + "out.csv"

        // getFile saves under the name the server gives; learn where.
        var saved: String?
        let (probeError, _) = run("getFile probe") { r in
            sdk.getFile(fileId: "f") { result in
                if case .Success(let response) = result { saved = response.localFilePath }
                r(self.err(result))
            }
        }
        XCTAssertNil(probeError)
        let savedPath = try XCTUnwrap(saved)
        defer { try? FileManager.default.removeItem(atPath: savedPath) }

        let calls: [(String, String, (@escaping Report) -> ())] = [
            ("getFile", savedPath, { r in sdk.getFile(fileId: "f") { r(self.err($0)) } }),
            ("scoringGetFile", savedPath, { r in sdk.scoringGetFile(fileId: "f") { r(self.err($0)) } }),
            ("getFileStreaming", target, { r in sdk.getFileStreaming(fileId: "f", downloadPath: target) { r(self.err($0)) } }),
            ("scoringGetFileStreaming", target, { r in
                sdk.scoringGetFileStreaming(fileId: "f", downloadPath: target) { r(self.err($0)) }
            }),
            ("emailFinderGetFile", target, { r in sdk.emailFinderGetFile(fileId: "f", downloadPath: target) { r(self.err($0)) } }),
            ("domainSearchGetFile", target, { r in sdk.domainSearchGetFile(fileId: "f", downloadPath: target) { r(self.err($0)) } }),
        ]
        func listing(_ path: String) -> [String] {
            ((try? FileManager.default.contentsOfDirectory(atPath: (path as NSString).deletingLastPathComponent)) ?? [])
                .sorted()
        }
        for (name, path, call) in calls {
            try "OLD".write(toFile: path, atomically: true, encoding: .utf8)
            let before = listing(path)
            var error: Error?
            withFileSizeLimit(1024) { error = run("\(name) limited", call).0 }
            XCTAssertNotNil(error, "\(name) reported success for a file it could not write")
            XCTAssertEqual(try? String(contentsOfFile: path, encoding: .utf8), "OLD", "\(name) did not keep the old file")
            XCTAssertEqual(listing(path), before, "\(name) left a partial or temporary file")

            let (unlimited, _) = run("\(name) unlimited", call)
            XCTAssertNil(unlimited, "\(name): \(describe(unlimited))")
            let written = (try? String(contentsOfFile: path, encoding: .utf8)) ?? ""
            XCTAssertTrue(written.hasPrefix("email,status\nrow0@example.com") && written.count > 4096,
                          "\(name) did not replace the old file: \(written.prefix(40))")
            XCTAssertEqual(listing(path), before, "\(name) left a temporary file")
        }
    }

    /// A 2xx sent as text/html is refused on every call, JSON calls
    /// included, even when its body is exactly what the call would take for
    /// its result: an error with status 200 and no file. The same bodies
    /// under their own content types succeed (on all but the 11 calls whose
    /// result has another shape, which fail with status 200), so the content
    /// type alone is what is refused.
    func testAnHtmlContentTypeIsRefusedWhateverTheBody() {
        let (okSdk, okWarmup) = clients("typed-ok-key")
        let control = everyCall(okSdk, okWarmup)
        XCTAssertGreaterThanOrEqual(control.count, 64 + 26)
        var accepted = 0
        for (name, call) in control {
            let (error, _) = run("typed-ok \(name)", call)
            if error == nil { accepted += 1 }
        }
        XCTAssertGreaterThanOrEqual(accepted, control.count - 11)
        let (sdk, warmup) = clients("html-type-ok-key")
        for (name, call) in everyCall(sdk, warmup) {
            try? FileManager.default.removeItem(atPath: download)
            let (error, sent) = run("html-type \(name)", call)
            XCTAssertEqual(sent.count, 1, name)
            guard let error = error else {
                XCTFail("html-type \(name) took a text/html answer for its result")
                continue
            }
            XCTAssertEqual((error as? ZBError)?.statusCode, 200, "html-type \(name): \(describe(error))")
            XCTAssertFalse(FileManager.default.fileExists(atPath: download), "html-type \(name) saved a file")
        }
    }

    /// Each form a secret can take when a server echoes a URL-encoded
    /// request, of the secret as sent and of each of its JSON-escaped forms
    /// (loosely, strictly and form-encoded), is masked whole. The secret has
    /// a space, '"', "/", "+", "%", "&", "=", "<", ">", "'" and "\" so the
    /// forms differ; dropping any one form leaves part of the secret behind.
    func testEveryUrlEncodedFormOfASecretIsMasked() {
        let secret = #"se cr"e/t+k%e&y=v<a>l'u\e"#
        let echoes = [secret] + jsonEscapedEchoes(secret) + urlEncodedEchoes(secret)
        let unique = Array(Set(echoes)).sorted()
        // As sent, 4 JSON-escaped, 15 URL-encoded (some coincide).
        XCTAssertGreaterThanOrEqual(unique.count, 16)
        for echo in unique {
            let text = "Bad request: [\(echo)] end"
            XCTAssertEqual(ZeroBounceSDK.redacting([secret], in: text), "Bad request: [***] end", echo)
            let error = ZBError.httpError(message: text, statusCode: 400)
            if case .httpError(let message, _) = ZeroBounceSDK.redacting([secret], in: error) as? ZBError {
                XCTAssertEqual(message, "Bad request: [***] end", echo)
            } else {
                XCTFail("redacting changed the error case")
            }
        }
    }

    /// A 2xx body the SDK cannot read as the call's answer is an API error
    /// with status 200 (standard §3) on every public request method, Warmup
    /// included: plain text, CSV sent as `application/json`, and a long
    /// non-JSON body. A JSON array, which no call but the raw-JSON ones
    /// takes, is either their result or such an error. Never a
    /// `.decodeError` or a bare `NSCocoaErrorDomain` error without a status.
    /// The downloads may take plain text for the file; any error they give
    /// still carries the status.
    func testAnUnreadable2xxBodyIsAnErrorWithStatus200OnEveryCall() {
        for key in ["plain-200-key", "dl-json-type-key", "malformed-key", "dl-json-array-key"] {
            let (sdk, warmup) = clients(key)
            let calls = everyCall(sdk, warmup)
            // That everyCall reaches every public request method is checked
            // against the sources by testTheSweepCoversEveryPublicRequestMethod.
            XCTAssertGreaterThanOrEqual(calls.count, 64 + 26)
            for (name, call) in calls {
                try? FileManager.default.removeItem(atPath: download)
                let (error, sent) = run("\(key) \(name)", call)
                XCTAssertEqual(sent.count, 1, "\(key) \(name)")
                let isDownload = name.lowercased().contains("getfile") || name.hasPrefix("warmup download")
                guard let error = error else {
                    if !isDownload && key != "dl-json-array-key" {
                        XCTFail("\(key) \(name) took an unreadable body for its result")
                    }
                    continue
                }
                guard case .httpError(_, let status)? = error as? ZBError else {
                    XCTFail("\(key) \(name): not an httpError: \(error)")
                    continue
                }
                XCTAssertEqual(status, 200, "\(key) \(name): \(describe(error))")
            }
        }
    }

    /// Every spelling of a secret composed from the encodings an echoing
    /// server can apply, up to two deep, is masked whole: {as sent,
    /// JSON-escaped, JSON-escaped with `\/`} x {as is, percent-encoded with
    /// `%20`, form-encoded with `+`}, and JSON-escaped twice with and
    /// without `\/`. The encoders are Foundation's own, apart from the
    /// SDK's list, so dropping any one of the SDK's generators fails here.
    func testEveryComposedSpellingOfASecretIsMasked() {
        let secret = #"se cr"e/t+k%e&y=v<a>l'u\e"#
        func json(_ slash: Bool) -> (String) -> String {
            return { text in
                let options: JSONSerialization.WritingOptions = slash ? [] : [.withoutEscapingSlashes]
                let data = try! JSONSerialization.data(withJSONObject: [text], options: options)
                return String(String(decoding: data, as: UTF8.self).dropFirst(2).dropLast(2))
            }
        }
        var strict = CharacterSet.alphanumerics
        strict.insert(charactersIn: "-._~")
        let percent: (String) -> String = { $0.addingPercentEncoding(withAllowedCharacters: strict)! }
        let plus: (String) -> String = { percent($0).replacingOccurrences(of: "%20", with: "+") }
        let identity: (String) -> String = { $0 }
        var forms: [String: String] = [:]
        for (escapeName, escape) in [("raw", identity), ("json", json(false)), ("json\\/", json(true))] {
            for (urlName, url) in [("", identity), (" %20", percent), (" +", plus)] {
                forms[escapeName + urlName] = url(escape(secret))
            }
        }
        forms["json json"] = json(false)(json(false)(secret))
        forms["json\\/ json\\/"] = json(true)(json(true)(secret))
        // Each generator changes the secret, so no form stands in for another.
        XCTAssertEqual(Set(forms.values).count, 11, "\(forms)")
        for (name, form) in forms.sorted(by: { $0.key < $1.key }) {
            let text = "Bad request: [\(form)] end"
            XCTAssertEqual(ZeroBounceSDK.redacting([secret], in: text), "Bad request: [***] end", "\(name): \(form)")
        }
    }
}

/// One encoding a server or proxy may apply: URL-encoding with a space as %20
/// (0) or "+" (1), JSON escaping (2), JSON escaping with "/" as `\/` (3).
private func fuzzEncode(_ text: String, _ how: Int) -> String {
    var out = ""
    for byte in text.utf8 {
        let scalar = Character(Unicode.Scalar(byte))
        if how >= 2 {
            if byte == 0x22 || byte == 0x5C || (how == 3 && byte == 0x2F) { out += "\\" }
            out.append(scalar)
        } else if (0x41...0x5A).contains(byte) || (0x61...0x7A).contains(byte) || (0x30...0x39).contains(byte)
                    || byte == 0x2D || byte == 0x2E || byte == 0x5F || byte == 0x7E {
            out.append(scalar)
        } else if byte == 0x20 && how == 1 {
            out += "+"
        } else {
            out += String(format: "%%%02X", byte)
        }
    }
    return out
}

/// One decoding, written apart from the SDK's own: %XX (0), %XX and "+" (1),
/// JSON unescaping (2).
private func fuzzDecode(_ text: String, _ how: Int) -> String {
    let bytes = Array(text.utf8)
    var out: [UInt8] = []
    var i = 0
    func hex(_ b: UInt8) -> UInt8? { UInt8(String(UnicodeScalar(b)), radix: 16) }
    while i < bytes.count {
        if how < 2, bytes[i] == 0x25, i + 2 < bytes.count, let h = hex(bytes[i + 1]), let l = hex(bytes[i + 2]) {
            out.append(h * 16 + l)
            i += 3
        } else if how == 1, bytes[i] == 0x2B {
            out.append(0x20)
            i += 1
        } else if how == 2, bytes[i] == 0x5C, i + 1 < bytes.count,
                  let to = [0x22: 0x22, 0x5C: 0x5C, 0x2F: 0x2F, 0x62: 0x08, 0x66: 0x0C, 0x6E: 0x0A, 0x72: 0x0D,
                            0x74: 0x09][Int(bytes[i + 1])] {
            out.append(UInt8(to))
            i += 2
        } else if how == 2, bytes[i] == 0x5C, i + 5 < bytes.count, bytes[i + 1] == 0x75,
                  let code = UInt32(String(decoding: bytes[i + 2...i + 5], as: UTF8.self), radix: 16),
                  let scalar = Unicode.Scalar(code) {
            out.append(contentsOf: Array(String(Character(scalar)).utf8))
            i += 6
        } else {
            out.append(bytes[i])
            i += 1
        }
    }
    return String(decoding: out, as: UTF8.self)
}

/// Whether `secret` is in `text` or in any view of it decoded up to `layers`
/// times, in any order.
private func fuzzReadable(_ text: String, _ secret: String, _ layers: Int = 3) -> Bool {
    if text.contains(secret) { return true }
    guard layers > 0 else { return false }
    return (0..<3).contains { fuzzReadable(fuzzDecode(text, $0), secret, layers - 1) }
}

/// A fixed linear congruential generator, so a failing round repeats.
private struct FuzzRandom {
    var state: UInt64
    mutating func next(_ bound: Int) -> Int {
        state = state &* 6364136223846793005 &+ 1442695040888963407
        return Int((state >> 33) % UInt64(bound))
    }
}

/// A random composition of up to three encodings of `secret`, and the
/// sequence used, e.g. "2,0".
private func fuzzSpelling(_ secret: String, _ random: inout FuzzRandom) -> (String, String) {
    var text = secret
    var steps: [String] = []
    for _ in 0..<random.next(4) {
        let how = random.next(4)
        text = fuzzEncode(text, how)
        steps.append(String(how))
    }
    return (text, steps.joined(separator: ","))
}

/// A body quoting a spelling with a 400: a JSON error (one more JSON escape,
/// which the SDK's parser undoes) or a text one.
private func fuzzEcho(_ spelling: String, _ round: Int) -> (status: Int, contentType: String, body: Data) {
    if round % 2 == 1 {
        return (400, "application/json", Data((#"{"error":"Invalid API key "# + fuzzEncode(spelling, 2) + #""}"#).utf8))
    }
    return (400, "text/plain", Data("Bad Request: [\(spelling)] end".utf8))
}

extension TransportSafetyTests {
    /// The bodies of `fixtures/strict-json-corpus.tsv` beside this file, a
    /// byte-identical copy of
    /// sdk-docs/skills/zerobounce-sdk/references/strict-json-corpus.tsv in
    /// zerobounce/sdk-docs (standard section 3, check E7); update it from
    /// there. Each line is REJECT or ACCEPT, a tab, and the body as a
    /// JSON-encoded string.
    private func strictJsonCorpus() throws -> [(accept: Bool, body: Data, line: String)] {
        let url = URL(fileURLWithPath: #filePath).deletingLastPathComponent()
            .appendingPathComponent("fixtures").appendingPathComponent("strict-json-corpus.tsv")
        let text = try String(contentsOf: url, encoding: .utf8)
        var entries: [(accept: Bool, body: Data, line: String)] = []
        for line in text.components(separatedBy: "\n") where !line.isEmpty && !line.hasPrefix("#") {
            let parts = line.split(separator: "\t", maxSplits: 1).map(String.init)
            XCTAssertEqual(parts.count, 2, line)
            XCTAssertTrue(parts[0] == "ACCEPT" || parts[0] == "REJECT", line)
            // The field is one JSON string. It is unescaped here rather than
            // by JSONSerialization, whose bridged string loses a leading
            // U+FEFF on its way to UTF-8.
            let field = parts[1]
            guard field.count >= 2, field.hasPrefix("\""), field.hasSuffix("\"") else {
                XCTFail("not a JSON string: \(line)")
                continue
            }
            let body = fuzzDecode(String(field.dropFirst().dropLast()), 2)
            entries.append((parts[0] == "ACCEPT", Data(body.utf8), line))
        }
        // 42 REJECT and 9 ACCEPT lines when this was written; the NUL body
        // decodes whole.
        XCTAssertGreaterThanOrEqual(entries.count, 51)
        XCTAssertTrue(entries.contains { $0.body == Data(Array(#"{"a":1}"#.utf8) + [0]) })
        XCTAssertTrue(entries.contains { $0.body == Data([0xEF, 0xBB, 0xBF] + Array(#"{"a":1}"#.utf8)) })
        return entries
    }

    /// Every public call against every corpus body on an HTTP 200
    /// application/json: a REJECT body is an error with status 200, an
    /// ACCEPT body is read as JSON. The downloads take any application/json
    /// answer as the API's error; an empty 2xx is a Warmup JSON call's and
    /// deleteInboxPlacementTest's documented empty success. A call whose
    /// result needs a shape an ACCEPT body lacks (a dictionary, a model's
    /// fields) reports that with status 200, not as invalid JSON.
    func testEveryJsonCallTakesOnlyStrictJson() throws {
        let corpus = try strictJsonCorpus()
        let (sdk, warmup) = clients("corpus-key")
        defer {
            OfflineURLProtocol.lock.lock()
            OfflineURLProtocol.scripted = nil
            OfflineURLProtocol.lock.unlock()
        }
        for entry in corpus {
            OfflineURLProtocol.lock.lock()
            OfflineURLProtocol.scripted = (200, "application/json", entry.body)
            OfflineURLProtocol.lock.unlock()
            for (name, call) in everyCall(sdk, warmup) {
                try? FileManager.default.removeItem(atPath: download)
                let label = "\(name) with \(entry.line)"
                let (error, sent) = run(label, call)
                XCTAssertEqual(sent.count, 1, label)
                let isDownload = name.lowercased().contains("getfile") || name.hasPrefix("warmup download")
                let emptySuccess = entry.body.isEmpty
                    && (name.hasPrefix("warmup ") || name == "deleteInboxPlacementTest")
                if isDownload || (!entry.accept && !emptySuccess) {
                    guard let error = error else {
                        XCTFail("\(label): succeeded")
                        continue
                    }
                    XCTAssertEqual((error as? ZBError)?.statusCode, 200, "\(label): \(describe(error))")
                } else if let error = error {
                    if emptySuccess || !entry.accept {
                        XCTFail("\(label): \(describe(error))")
                    } else {
                        XCTAssertEqual((error as? ZBError)?.statusCode, 200, "\(label): \(describe(error))")
                        XCTAssertFalse(describe(error).contains("not valid JSON"), "\(label): \(describe(error))")
                    }
                }
                XCTAssertFalse(FileManager.default.fileExists(atPath: download), "\(label) saved a file")
            }
        }
    }

    /// Every text a caller can read from an error.
    private func readableTexts(_ error: Error) -> [String] {
        var texts = ["\(error)", String(reflecting: error), error.localizedDescription, describe(error)]
        var dumped = ""
        dump(error, to: &dumped)
        texts.append(dumped)
        texts.append("\((error as NSError).userInfo)")
        return texts
    }

    /// Standard section 3: whatever composition of up to three URL and JSON
    /// encodings a body uses to quote the API key, the Warmup key or the SMTP
    /// username or password, no decoded view of any error holds it. Seeded,
    /// so a failure repeats.
    func testRedactionIsClosedUnderEncoding() {
        let key = #"fz a"b/c\d+e%f&g=h<i>j'k"#
        var random = FuzzRandom(state: 20261112)
        defer {
            OfflineURLProtocol.lock.lock()
            OfflineURLProtocol.scripted = nil
            OfflineURLProtocol.lock.unlock()
        }
        let (sdk, warmup) = clients(key)
        for round in 0..<40 {
            let (spelling, steps) = fuzzSpelling(key, &random)
            OfflineURLProtocol.lock.lock()
            OfflineURLProtocol.scripted = fuzzEcho(spelling, round)
            OfflineURLProtocol.lock.unlock()
            for (name, call) in everyCall(sdk, warmup) {
                let label = "\(name), encodings [\(steps)]"
                let (error, _) = run(label, call)
                guard let error = error else {
                    XCTFail("\(label): succeeded")
                    continue
                }
                if let text = readableTexts(error).first(where: { fuzzReadable($0, key) }) {
                    XCTFail("\(label): \(text)")
                }
            }
        }
        let user = #"us a"b/c\d+e%f&g=h<i>j'k"#
        let password = #"pw a"b/c\d+e%f&g=h<i>j'k"#
        let smtp = ZeroBounceWarmup()
        smtp.initialize(apiKey: "fuzz-smtp-warmup-key")
        for round in 0..<200 {
            let secret = round % 3 == 0 ? user : password
            let (spelling, steps) = fuzzSpelling(secret, &random)
            OfflineURLProtocol.lock.lock()
            OfflineURLProtocol.scripted = fuzzEcho(spelling, round)
            OfflineURLProtocol.lock.unlock()
            let label = "testSmtpConfiguration, encodings [\(steps)]"
            let (error, _) = run(label) { r in
                smtp.testSmtpConfiguration(fromAddress: "s@example.com", username: user, password: password,
                                           server: "smtp.example.com", port: 587) { r(self.err($0)) }
            }
            guard let error = error else {
                XCTFail("\(label): succeeded")
                continue
            }
            if let text = readableTexts(error).first(where: { fuzzReadable($0, secret) }) {
                XCTFail("\(label): \(text)")
            }
        }
    }

    /// A spelling no list of generated forms covers (three URL layers) is
    /// dropped whole, with a message that says why; text without the secret
    /// is kept as it is.
    func testABodyStillHoldingTheKeyAfterMaskingIsDropped() {
        let key = #"fz a"b/c\d+e%f&g=h<i>j'k"#
        let thrice = fuzzEncode(fuzzEncode(fuzzEncode(key, 0), 0), 1)
        XCTAssertEqual(ZeroBounceSDK.redacting([key], in: "echo [\(thrice)] end"), ZeroBounceSDK.secretOmittedMessage)
        let error = ZeroBounceSDK.redacting([key], in: ZBError.httpError(message: "echo [\(thrice)] end", statusCode: 400))
        XCTAssertEqual((error as? ZBError)?.errorDescription, ZeroBounceSDK.secretOmittedMessage)
        XCTAssertEqual(ZeroBounceSDK.redacting([key], in: #"nothing secret %41 A"#), #"nothing secret %41 A"#)
    }

    private func script(_ status: Int, _ contentType: String, _ body: String) {
        OfflineURLProtocol.lock.lock()
        OfflineURLProtocol.scripted = (status, contentType, Data(body.utf8))
        OfflineURLProtocol.lock.unlock()
    }

    /// E7: JSON of a shape no typed call reads (a number, a string, true,
    /// null, an array where an object is read) is an API error with status
    /// 200 on every typed call, never a result filled with defaults. A
    /// raw-JSON call may hand it over.
    func testTypedCallsRejectJsonOfTheWrongShape() {
        defer { OfflineURLProtocol.lock.lock(); OfflineURLProtocol.scripted = nil; OfflineURLProtocol.lock.unlock() }
        let (sdk, warmup) = clients("shape-key")
        var typed = 0
        // Arrays a decoder could read by position too.
        for body in ["0", "1.5", "true", "false", "null", "\"x\"", "[]", "[{}]", " [ ] ", "{}",
                     #"["x"]"#, #"["a@example.com",10]"#, #"[true,"3"]"#, #"["7"]"#, #"["a@b.c","valid"]"#] {
            script(200, "application/json", body)
            for (name, call) in everyCall(sdk, warmup) {
                let isDownload = name.lowercased().contains("getfile") || name.hasPrefix("warmup download")
                if isDownload { continue }
                let label = "\(name) with \(body)"
                TransportSafetyTests.rawResultSeen = false
                let (error, _) = run(label, call)
                let raw = TransportSafetyTests.rawResultSeen
                // A typed call that errors never reaches a raw overload, so
                // only a success tells which kind it was.
                if let error = error {
                    XCTAssertEqual((error as? ZBError)?.statusCode, 200, "\(label): \(describe(error))")
                    if !raw { typed += 1 }
                    continue
                }
                let array = body.trimmingCharacters(in: .whitespaces).hasPrefix("[")
                let object = body == "{}"
                // listS3files reads an array; the other typed calls an object
                // ({} decodes when every field is optional).
                // listS3files takes an array of objects only.
                let listOfObjects = array && !body.contains("\"")
                if !raw && !(name == "listS3files" && listOfObjects) && !object {
                    XCTFail("\(label): a typed call succeeded")
                }
            }
        }
        XCTAssertGreaterThan(typed, 300)
    }

    /// checks.md E7: getCredits, validate and each validateBatch row with a
    /// missing, null or wrong-typed required field fail with status 200;
    /// nothing is coerced or defaulted. A greylist answer that carries its
    /// text in Message is still a result.
    func testTypedCallsRejectFieldsOfTheWrongType() {
        defer { OfflineURLProtocol.lock.lock(); OfflineURLProtocol.scripted = nil; OfflineURLProtocol.lock.unlock() }
        let (sdk, warmup) = clients("field-types")
        let calls = Dictionary(uniqueKeysWithValues: everyCall(sdk, warmup))
        func expectError(_ name: String, _ body: String) {
            script(200, "application/json", body)
            let (error, _) = run("\(name) with \(body)", calls[name]!)
            XCTAssertEqual((error as? ZBError)?.statusCode, 200, "\(name) with \(body): \(describe(error))")
        }
        // A JSON integer is an answer only in the range of Int32.
        for body in [#"{}"#, #"{"Credits":null}"#, #"{"Credits":true}"#, #"{"Credits":5.5}"#,
                     #"{"Credits":"abc"}"#, #"{"Credits":"5.0"}"#, #"{"Credits":""}"#, #"{"Credits":" 5"}"#,
                     #"{"Credits":"5abc"}"#, #"{"Credits":"99999999999999999999"}"#, #"{"Credits":[1]}"#,
                     #"{"Credits":{}}"#, #"{"Credits":2147483648}"#, #"{"Credits":-2147483649}"#,
                     #"{"Credits":"2147483648"}"#, #"{"Credits":"-2147483649"}"#,
                     #"{"Credits":9223372036854775808}"#, #"{"Credits":99999999999999999999}"#] {
            expectError("getCredits", body)
        }
        let rows = [#"{}"#, #"{"address":true,"status":"valid"}"#, #"{"address":"a@b.c","status":5}"#,
                    #"{"status":"valid"}"#, #"{"address":"a@b.c"}"#, #"{"address":null,"status":"valid"}"#,
                    #"{"address":"a@b.c","status":null}"#, #"{"address":"a@b.c","status":"valid","Message":7}"#]
        for body in rows {
            expectError("validate", body)
            expectError("validate POST", body)
            expectError("validateBatch", #"{"email_batch":["# + body + #"],"errors":[]}"#)
            expectError("validateBatch options", #"{"email_batch":["# + body + #"],"errors":[]}"#)
        }
    }

    /// Standard section 3: a null or missing optional list reads as empty, a
    /// null file_id as "", and a sendfile message that is a list of strings is
    /// joined with a line feed. Decoded directly, so each case fails on its own.
    func testNullAndMissingOptionalFieldsDecodeAsEmpty() throws {
        let decoder = JSONDecoder()
        let nullLists = try decoder.decode(ZBValidateBatchResponse.self,
                                           from: Data(#"{"email_batch":null,"errors":null}"#.utf8))
        XCTAssertEqual(nullLists.emailBatch.count, 0)
        XCTAssertEqual(nullLists.errors.count, 0)
        let missingLists = try decoder.decode(ZBValidateBatchResponse.self, from: Data(#"{"errors":[]}"#.utf8))
        XCTAssertEqual(missingLists.emailBatch.count, 0)
        let domain = try decoder.decode(ZBDomainSearchResponse.self, from: Data(#"{"domain":"example.com","company_name":"","format":"first.last","confidence":"high","did_you_mean":"","failure_reason":"","other_domain_formats":null}"#.utf8))
        XCTAssertEqual(domain.otherDomainFormats.count, 0)
        let list = try decoder.decode(ZBSendFileResponse.self, from: Data(#"{"success":false,"message":["First error","Second error"],"file_name":"f.csv","file_id":null}"#.utf8))
        XCTAssertEqual(list.message, "First error\nSecond error")
        XCTAssertEqual(list.fileId, "")
        let text = try decoder.decode(ZBSendFileResponse.self, from: Data(#"{"success":true,"message":"File Accepted","file_name":"f.csv","file_id":"fid"}"#.utf8))
        XCTAssertEqual(text.message, "File Accepted")
        let none = try decoder.decode(ZBSendFileResponse.self, from: Data(#"{"success":true,"message":null,"file_name":"f.csv","file_id":"fid"}"#.utf8))
        XCTAssertNil(none.message)
    }

    /// E7 ACCEPT: the documented example responses (zerobounce.net/docs, as
    /// the SDKs' fixtures carry them) still parse, nulls included.
    func testDocumentedExamplesStillParse() {
        defer { OfflineURLProtocol.lock.lock(); OfflineURLProtocol.scripted = nil; OfflineURLProtocol.lock.unlock() }
        let (sdk, warmup) = clients("documented")
        let calls = Dictionary(uniqueKeysWithValues: everyCall(sdk, warmup))
        let row = #"{"address":"valid@example.com","status":"valid","sub_status":"","free_email":false,"did_you_mean":null,"account":null,"domain":null,"domain_age_days":"9692","smtp_provider":"example","catchall_domain":false,"mx_found":"true","mx_record":"mx.example.com","firstname":"zero","lastname":"bounce","gender":"male","country":"United States","region":"Florida","city":"West Palm Beach","zipcode":"33401","processed_at":"2023-03-23 13:30:28.105"}"#
        let nullRow = #"{"address":"invalid@example.com","status":"invalid","sub_status":"failed_syntax_check","free_email":false,"did_you_mean":null,"account":"","domain":null,"domain_age_days":"","smtp_provider":"","mx_found":"false","mx_record":null,"firstname":"","lastname":"","gender":"","country":null,"region":null,"city":null,"zipcode":null,"processed_at":"2023-04-05 08:55:40.661"}"#
        let examples: [(String, String)] = [
            ("getCredits", #"{"Credits":"123456"}"#),
            ("getCredits", #"{"Credits":"-1"}"#),
            // Credits as a JSON integer: zerobounce.net's own getcredits
            // example, verbatim, and the ends of the Int32 range.
            ("getCredits", #"{"Credits":2375323}"#),
            ("getCredits", #"{"Credits":-1}"#),
            ("getCredits", #"{"Credits":2147483647}"#),
            ("getCredits", #"{"Credits":-2147483648}"#),
            // zerobounce.net, verbatim: batch validate (three rows), get-api-usage, file status with "N/A".
            ("validateBatch", "{\n      \"email_batch\": [\n          {\n              \"address\": \"john.doe@zerobounce.net\",\n              \"status\": \"valid\",\n              \"sub_status\": \"\",\n              \"free_email\": false,\n              \"catchall_domain\": true,\n              \"did_you_mean\": null,\n              \"account\": \"johndoe\",\n              \"domain\": \"zerobounce.net\",\n              \"domain_age_days\": \"3431\",\n              \"active_in_days\": \"30\",\n              \"active_first_seen\": \"2026-02-25\",\n              \"smtp_provider\": \"g-suite\",\n              \"mx_found\": \"true\",\n              \"mx_record\": \"aspmx.l.google.com\",\n              \"firstname\": \"dan\",\n              \"lastname\": \"cotet\",\n              \"gender\": \"male\",\n              \"country\": null,\n              \"region\": null,\n              \"city\": null,\n              \"zipcode\": null,\n              \"processed_at\": \"2026-06-18 07:05:00.033\"\n          },\n          {\n              \"address\": \"invalid@example.com\",\n              \"status\": \"invalid\",\n              \"sub_status\": \"mailbox_not_found\",\n              \"free_email\": false,\n              \"did_you_mean\": null,\n              \"account\": null,\n              \"domain\": null,\n              \"domain_age_days\": \"9692\",\n              \"active_in_days\": \"365\",\n              \"active_first_seen\": \"2026-02-25\",\n              \"smtp_provider\": \"example\",\n              \"mx_found\": \"true\",\n              \"mx_record\": \"mx.example.com\",\n              \"catchall_domain\": false,\n              \"firstname\": \"zero\",\n              \"lastname\": \"bounce\",\n              \"gender\": \"male\",\n              \"country\": null,\n              \"region\": null,\n              \"city\": null,\n              \"zipcode\": null,\n              \"processed_at\": \"2020-09-17 17:43:11.830\"\n          },\n          {\n              \"address\": \"disposable@example.com\",\n              \"status\": \"do_not_mail\",\n              \"sub_status\": \"disposable\",\n              \"free_email\": false,\n              \"did_you_mean\": null,\n              \"account\": null,\n              \"domain\": null,\n              \"domain_age_days\": \"9692\",\n              \"active_in_days\": \"365\",\n              \"active_first_seen\": \"2026-02-25\",\n              \"smtp_provider\": \"example\",\n              \"mx_found\": \"true\",\n              \"mx_record\": \"mx.example.com\",\n              \"catchall_domain\": false,\n              \"firstname\": \"zero\",\n              \"lastname\": \"bounce\",\n              \"gender\": \"male\",\n              \"country\": null,\n              \"region\": null,\n              \"city\": null,\n              \"zipcode\": null,\n              \"processed_at\": \"2020-09-17 17:43:11.830\"\n          }\n      ],\n      \"errors\": []\n  }"),
            ("getApiUsage", "{\n      \"total\": 120,\n      \"status_valid\": 17,\n      \"status_invalid\": 69,\n      \"status_catch_all\": 9,\n      \"status_do_not_mail\": 16,\n      \"status_spamtrap\": 0,\n      \"status_unknown\": 6,\n      \"sub_status_toxic\": 0,\n      \"sub_status_disposable\": 1,\n      \"sub_status_role_based\": 1,\n      \"sub_status_possible_trap\": 0,\n      \"sub_status_global_suppression\": 14,\n      \"sub_status_timeout_exceeded\": 0,\n      \"sub_status_mail_server_temporary_error\": 0,\n      \"sub_status_mail_server_did_not_respond\": 0,\n      \"sub_status_greylisted\": 6,\n      \"sub_status_antispam_system\": 0,\n      \"sub_status_does_not_accept_mail\": 27,\n      \"sub_status_exception_occurred\": 0,\n      \"sub_status_failed_syntax_check\": 20,\n      \"sub_status_mailbox_not_found\": 12,\n      \"sub_status_unroutable_ip_address\": 0,\n      \"sub_status_possible_typo\": 0,\n      \"sub_status_no_dns_entries\": 10,\n      \"sub_status_role_based_catch_all\": 0,\n      \"sub_status_mailbox_quota_exceeded\": 0,\n      \"sub_status_forcible_disconnect\": 0,\n      \"sub_status_failed_smtp_connection\": 0,\n      \"sub_status_leading_period_removed\": 0,\n      \"sub_status_alias_address\": 2,\n      \"sub_status_mx_forward\": 0,\n      \"sub_status_alternate\": 0,\n      \"sub_status_blocked\": 0,\n      \"sub_status_allowed\": 0,\n      \"start_date\": \"1/1/2023\",\n      \"end_date\": \"1/30/2024\"\n    }"),
            ("fileStatus", "{\n    \"success\": true,\n    \"file_id\": \"aaaaaaaa-zzzz-xxxx-yyyy-5003727fffff\",\n    \"file_name\": \"Your file name.csv\",\n    \"upload_date\": \"2023-04-28T15:25:41Z\",\n    \"file_status\": \"Complete\",\n    \"file_phase_2_status\": \"N/A\",\n    \"complete_percentage\": \"100%\",\n    \"return_url\": \"Your return URL if provided when calling sendfile API\"\n  }"),
            ("getActivityData", #"{"found":true,"active_in_days":"180"}"#),
            ("getActivityData", #"{"found":false,"active_in_days":null}"#),
            ("validate", row),
            ("validate", nullRow),
            ("validate", #"{"Message":"Greylist validation still in progress. Please try again later."}"#),
            ("validate", #"{"address":"a@example.com","Message":"Greylisted email, we will retry"}"#),
            ("validateBatch", #"{"email_batch":["# + row + #"],"errors":[{"error":"Mock error message","email_address":"invalid@example.com"}]}"#),
            ("validateBatch", #"{"email_batch":[],"errors":[{"error":"Mock error message","email_address":"invalid@example.com"}]}"#),
            ("validateBatch", #"{"email_batch":["# + row + #"],"errors":[]}"#),
            ("sendFile data", #"{"success":true,"message":"File Accepted","file_name":"emails2.txt","file_id":"e90e9b1d-8dc7-40eb-a7d9-999d52086a56"}"#),
            ("fileStatus", #"{"success":true,"file_id":"e90e9b1d-8dc7-40eb-a7d9-999d52086a56","file_name":"emails2.txt","upload_date":"2023-04-26T17:52:23Z","file_status":"Processing","complete_percentage":"100%","error_reason":null,"return_url":"https://mock.value.com/"}"#),
            ("deleteFile", #"{"success":true,"message":"File Deleted","file_name":"emails2.txt","file_id":"e90e9b1d-8dc7-40eb-a7d9-999d52086a56"}"#),
            ("findEmail domain", #"{"email":"john.doe@example.com","email_confidence":"high","domain":"","company_name":"Internet Assigned Numbers Authority","did_you_mean":"","failure_reason":""}"#),
            ("findDomain domain", #"{"domain":"example.com","company_name":"","format":"first.last","confidence":"high","did_you_mean":"","failure_reason":"","other_domain_formats":[{"format":"first_last","confidence":"high"},{"format":"first","confidence":"medium"}]}"#),
        ]
        for (name, body) in examples {
            script(200, "application/json", body)
            let (error, _) = run("\(name) with \(body)", calls[name]!)
            XCTAssertNil(error, "\(name) with \(body): \(describe(error))")
        }
        script(200, "application/json", #"{"Credits":2375323}"#)
        var credits: String?
        let (error, _) = run("getCredits value") { r in
            sdk.getCredits { result in
                if case .Success(let response) = result { credits = response.credits }
                r(nil)
            }
        }
        XCTAssertNil(error)
        XCTAssertEqual(credits, "2375323")
    }

    /// One step of a path into a JSON value: an object member or an item.
    private enum NestedStep { case key(String), index(Int) }

    /// Every path below root (objects' members and arrays' items).
    private func nestedPaths(_ value: Any, _ at: [NestedStep] = []) -> [[NestedStep]] {
        var out: [[NestedStep]] = []
        if let object = value as? [String: Any] {
            for (key, child) in object.sorted(by: { $0.key < $1.key }) {
                out.append(at + [.key(key)])
                out += nestedPaths(child, at + [.key(key)])
            }
        } else if let array = value as? [Any] {
            for (i, child) in array.enumerated() {
                out.append(at + [.index(i)])
                out += nestedPaths(child, at + [.index(i)])
            }
        }
        return out
    }

    private func nestedValue(_ root: Any, _ path: [NestedStep]) -> Any {
        var value = root
        for step in path {
            switch step {
            case .key(let key): value = (value as! [String: Any])[key]!
            case .index(let i): value = (value as! [Any])[i]
            }
        }
        return value
    }

    private func nestedReplacing(_ root: Any, _ path: [NestedStep], with new: Any) -> Any {
        guard let first = path.first else { return new }
        let rest = Array(path.dropFirst())
        switch first {
        case .key(let key):
            var object = root as! [String: Any]
            object[key] = nestedReplacing(object[key]!, rest, with: new)
            return object
        case .index(let i):
            var array = root as! [Any]
            array[i] = nestedReplacing(array[i], rest, with: new)
            return array
        }
    }

    /// The same value with the object member at `path` removed (an item of an
    /// array is never removed: only its members are).
    private func nestedRemoving(_ root: Any, _ path: [NestedStep]) -> Any {
        guard let first = path.first else { return root }
        let rest = Array(path.dropFirst())
        switch first {
        case .key(let key):
            var object = root as! [String: Any]
            if rest.isEmpty {
                object.removeValue(forKey: key)
            } else {
                object[key] = nestedRemoving(object[key]!, rest)
            }
            return object
        case .index(let i):
            var array = root as! [Any]
            array[i] = nestedRemoving(array[i], rest)
            return array
        }
    }

    /// The JSON type of a value JSONSerialization read: null, bool, int,
    /// float, string, array or object.
    private func nestedKind(_ value: Any) -> String {
        if value is NSNull { return "null" }
        if let number = value as? NSNumber {
            if CFGetTypeID(number) == CFBooleanGetTypeID() { return "bool" }
            return CFNumberIsFloatType(number) ? "float" : "int"
        }
        if value is String { return "string" }
        if value is [Any] { return "array" }
        return "object"
    }

    /// Standard section 3: a value of another JSON type than the documented
    /// one, at any path of an example (a nested object, an array item, a
    /// batch row, a row's field), is an API error with status 200. null is
    /// taken only for an optional object field; an array item that is null is
    /// a wrong type too. Credits also takes a JSON integer. The examples are
    /// copied verbatim from zerobounce.net/docs where the site has a success
    /// example, and from the repo's fixtures for the other typed calls.
    func testEveryNestedValueOfAnExampleIsTypeChecked() {
        defer { OfflineURLProtocol.lock.lock(); OfflineURLProtocol.scripted = nil; OfflineURLProtocol.lock.unlock() }
        let (sdk, warmup) = clients("nested-sweep")
        let calls = Dictionary(uniqueKeysWithValues: everyCall(sdk, warmup))
        let examples = documentedExamples()
        let replacements: [Any] = [NSNull(), true, 5, 5.5, "x", [Any](), [String: Any]()]
        // The other spelling a validate field takes: mx_found and free_email
        // as a boolean or the string "true"/"false", the activity fields as a
        // string or a whole number.
        let alsoTakes: [String: String] = ["mx_found": "bool", "free_email": "string-bool",
                                           "catchall_domain": "string-bool",
                                           "active_in_days": "int", "active_first_seen": "int"]
        var checked = 0
        for (name, body) in examples {
            script(200, "application/json", body)
            let (error, _) = run("\(name) with \(body)", calls[name]!)
            XCTAssertNil(error, "\(name) with \(body): \(describe(error))")
            let root = try! JSONSerialization.jsonObject(with: Data(body.utf8), options: [.fragmentsAllowed])
            // A greylist answer carries a text Message; a null Message is a result.
            let greylist = ((root as? [String: Any])?["Message"] as? String) != nil
            for path in nestedPaths(root) {
                let original = nestedValue(root, path)
                // A null in the example does not show the field's type.
                if original is NSNull { continue }
                var key: String? = nil
                if case .key(let k)? = path.last { key = k }
                for value in replacements where nestedKind(value) != nestedKind(original) {
                    // Standard section 3: only these fields are required, so a
                    // null anywhere else reads as the empty value. A file-job
                    // message takes a list of strings on every file-job answer.
                    let required = greylist ? key == "Message" : ["Credits", "address", "status"].contains(key ?? "")
                    let ok = (value is NSNull && key != nil && !required) ||
                        (key == "Credits" && nestedKind(value) == "int") ||
                        (name.hasPrefix("validate") && alsoTakes[key ?? ""] == nestedKind(value)) ||
                        (key == "message" && value is [Any])
                    let changed = String(decoding: try! JSONSerialization.data(
                        withJSONObject: nestedReplacing(root, path, with: value), options: [.fragmentsAllowed]), as: UTF8.self)
                    script(200, "application/json", changed)
                    let label = "\(name) \(path) = \(value): \(changed)"
                    let (error, _) = run(label, calls[name]!)
                    checked += 1
                    if ok {
                        XCTAssertNil(error, "\(label): \(describe(error))")
                    } else {
                        XCTAssertEqual((error as? ZBError)?.statusCode, 200, "\(label): \(describe(error))")
                    }
                }
            }
        }
        // 21 examples, about 580 substitutions when this was written.
        XCTAssertGreaterThanOrEqual(checked, 500)
    }

    /// Standard B: a missing optional field reads exactly like a null one.
    /// Every member of every documented example is removed in turn (top level,
    /// nested objects and batch rows); each call without it must still return
    /// its result. Required: Credits, address and status, and Message on a
    /// greylist answer.
    func testEveryNonRequiredKeyOfAnExampleMayBeMissing() throws {
        defer { OfflineURLProtocol.lock.lock(); OfflineURLProtocol.scripted = nil; OfflineURLProtocol.lock.unlock() }
        let (sdk, warmup) = clients("missing-key-sweep")
        let calls = Dictionary(uniqueKeysWithValues: everyCall(sdk, warmup))
        var checked = 0
        var refused: [String] = []
        for (name, body) in documentedExamples() {
            let root = try JSONSerialization.jsonObject(with: Data(body.utf8), options: [.fragmentsAllowed])
            let greylist = ((root as? [String: Any])?["Message"] as? String) != nil
            for path in nestedPaths(root) {
                guard case .key(let key)? = path.last else { continue }
                let required = greylist ? key == "Message" : ["Credits", "address", "status"].contains(key)
                if required { continue }
                let without = String(decoding: try JSONSerialization.data(
                    withJSONObject: nestedRemoving(root, path), options: [.fragmentsAllowed]), as: UTF8.self)
                script(200, "application/json", without)
                let (error, _) = run("\(name) without \(path)", calls[name]!)
                checked += 1
                if let error = error {
                    refused.append("\(name) without \(key): \(describe(error))")
                }
            }
        }
        XCTAssertEqual(refused, [], "a missing optional field was refused")
        XCTAssertGreaterThanOrEqual(checked, 150)
    }

    /// Standard section 3, per model: every stored property of each typed model
    /// is in its fixture (a reflection count), and a null in any field other
    /// than the required ones decodes and re-encodes as that field's empty
    /// value (or is absent, for an optional field). The required fields fail.
    func testNullReadsAsTheEmptyValueInEveryNonRequiredFieldOfEveryTypedModel() throws {
        let encoder = JSONEncoder()
        func isEmpty(_ value: Any) -> Bool {
            switch value {
            case let text as String: return text.isEmpty
            case let array as [Any]: return array.isEmpty
            case let object as [String: Any]: return object.isEmpty
            case let number as NSNumber:
                if CFGetTypeID(number) == CFBooleanGetTypeID() { return !number.boolValue }
                return number.doubleValue == 0
            default: return false
            }
        }
        for model in typedModelFixtures() {
            let original = try JSONSerialization.jsonObject(with: Data(model.json.utf8)) as! [String: Any]
            let decoded = try model.decode(Data(model.json.utf8))
            XCTAssertEqual(Mirror(reflecting: decoded).children.count, original.count,
                           "\(model.name): the fixture must carry every stored property")
            for key in original.keys.sorted() {
                var changed = original
                changed[key] = NSNull()
                var absent = original
                absent.removeValue(forKey: key)
                let data = try JSONSerialization.data(withJSONObject: changed)
                let missingData = try JSONSerialization.data(withJSONObject: absent)
                if model.required.contains(key) {
                    XCTAssertThrowsError(try model.decode(data), "\(model.name).\(key) is required")
                    XCTAssertThrowsError(try model.decode(missingData), "\(model.name).\(key) is required, and missing")
                    continue
                }
                let read: any Encodable
                do {
                    read = try model.decode(data)
                } catch {
                    XCTFail("\(model.name).\(key) = null must read as its empty value: \(error)")
                    continue
                }
                let encoded = try JSONSerialization.jsonObject(
                    with: encoder.encode(read), options: [.fragmentsAllowed]) as! [String: Any]
                if let value = encoded[key] {
                    XCTAssertTrue(isEmpty(value), "\(model.name).\(key) = null read \(value), not its empty value")
                }
                // Standard B: a missing optional field reads exactly like a null one.
                let readMissing: any Encodable
                do {
                    readMissing = try model.decode(missingData)
                } catch {
                    XCTFail("\(model.name) without \(key) must read as null does: \(error)")
                    continue
                }
                let encodedMissing = try JSONSerialization.jsonObject(
                    with: encoder.encode(readMissing), options: [.fragmentsAllowed]) as! [String: Any]
                XCTAssertTrue(NSDictionary(dictionary: encodedMissing).isEqual(to: encoded),
                              "\(model.name) without \(key) reads \(encodedMissing), null reads \(encoded)")
            }
        }
    }

    /// Standard section 3 and the file-job message: a `message` that is a list
    /// of strings is joined with a line feed on every file-job answer (send,
    /// delete and file status, scoring alike); a string, null or missing
    /// message reads as before. Decoded per model, so each one fails alone.
    func testFileJobMessageListIsJoinedOnEveryFileJob() throws {
        let decoder = JSONDecoder()
        let list = #"["First error","Second error"]"#
        let sent = try decoder.decode(ZBSendFileResponse.self,
                                      from: Data(#"{"success":true,"message":\#(list),"file_name":"f.csv","file_id":"fid"}"#.utf8))
        XCTAssertEqual(sent.message, "First error\nSecond error")
        let deleted = try decoder.decode(ZBDeleteFileResponse.self,
                                         from: Data(#"{"success":true,"message":\#(list),"file_name":"f.csv","file_id":"fid"}"#.utf8))
        XCTAssertEqual(deleted.message, "First error\nSecond error")
        let status = try decoder.decode(ZBFileStatusResponse.self,
                                        from: Data(#"{"success":true,"message":\#(list),"file_id":"fid","file_status":"Complete"}"#.utf8))
        XCTAssertEqual(status.message, "First error\nSecond error")
        let text = try decoder.decode(ZBDeleteFileResponse.self,
                                      from: Data(#"{"success":true,"message":"File Deleted","file_name":"f.csv","file_id":"fid"}"#.utf8))
        XCTAssertEqual(text.message, "File Deleted")
        let nullMessage = try decoder.decode(ZBFileStatusResponse.self,
                                             from: Data(#"{"success":true,"message":null,"file_id":"fid","file_status":"Complete"}"#.utf8))
        XCTAssertNil(nullMessage.message)
        let missing = try decoder.decode(ZBDeleteFileResponse.self,
                                         from: Data(#"{"success":true,"file_name":"f.csv","file_id":"fid"}"#.utf8))
        XCTAssertNil(missing.message)
        XCTAssertThrowsError(try decoder.decode(ZBFileStatusResponse.self,
                                                from: Data(#"{"success":true,"message":["a",5],"file_id":"fid","file_status":"Complete"}"#.utf8)))
        XCTAssertThrowsError(try decoder.decode(ZBDeleteFileResponse.self,
                                                from: Data(#"{"success":true,"message":{"a":"b"},"file_name":"f.csv","file_id":"fid"}"#.utf8)))

        // Through each call: the list answer is a result, not a decode error.
        defer { OfflineURLProtocol.lock.lock(); OfflineURLProtocol.scripted = nil; OfflineURLProtocol.lock.unlock() }
        let (sdk, warmup) = clients("file-message-key")
        let calls = Dictionary(uniqueKeysWithValues: everyCall(sdk, warmup))
        let body = #"{"success":true,"message":["Queued","Second line"],"file_name":"f.csv","file_id":"fid","file_status":"Complete"}"#
        for name in ["deleteFile", "scoringDeleteFile", "fileStatus", "scoringFileStatus"] {
            script(200, "application/json", body)
            let (error, _) = run("\(name) with a list message", calls[name]!)
            XCTAssertNil(error, "\(name): \(describe(error))")
        }
    }

    /// Standard E3, message-only: a finder or domain-search body whose only
    /// keys are message keys is an error with status 200, whatever the message
    /// value (text, blank, null, a list). A body with a finder field is an answer.
    func testAMessageOnlyFinderOrDomainBodyIsAnErrorWhateverItsValue() {
        defer { OfflineURLProtocol.lock.lock(); OfflineURLProtocol.scripted = nil; OfflineURLProtocol.lock.unlock() }
        let (sdk, warmup) = clients("message-only-key")
        let calls = Dictionary(uniqueKeysWithValues: everyCall(sdk, warmup))
        let names = ["findEmail domain", "findEmail company", "findDomain domain", "findDomain company", "guessFormat"]
        let bodies = [#"{"message":"Invalid API key"}"#, #"{"message":""}"#, #"{"message":null}"#,
                      #"{"message":["First","Second"]}"#, #"{"Message":"Dead key"}"#, #"{"detail":"  "}"#,
                      #"{"Message":5}"#, #"{"error":""}"#, #"{"Error":["x"]}"#, #"{"message":[]}"#,
                      #"{"error_message":null}"#, #"{"Message":true,"detail":null}"#]
        var checked = 0
        for body in bodies {
            for name in names {
                script(200, "application/json", body)
                let (error, _) = run("\(name) with \(body)", calls[name]!)
                checked += 1
                XCTAssertEqual((error as? ZBError)?.statusCode, 200, "\(name) with \(body): \(describe(error))")
            }
        }
        XCTAssertEqual(checked, names.count * bodies.count)
    }

    /// Standard E3: the message-only error carries the message text: the first
    /// non-blank message, a list joined with a line feed, or the generic text.
    /// Removing the join or the fallback fails this test.
    func testAMessageOnlyFinderErrorCarriesItsText() {
        defer { OfflineURLProtocol.lock.lock(); OfflineURLProtocol.scripted = nil; OfflineURLProtocol.lock.unlock() }
        let (sdk, warmup) = clients("message-text-key")
        let calls = Dictionary(uniqueKeysWithValues: everyCall(sdk, warmup))
        let cases: [(String, String)] = [
            (#"{"message":["First","Second"]}"#, "First\nSecond"),
            (#"{"Message":"Dead key"}"#, "Dead key"),
            (#"{"message":"  ","detail":"Quota exceeded"}"#, "Quota exceeded"),
            (#"{"message":null}"#, "ZeroBounce returned an error with no message text (HTTP 200)."),
        ]
        for (body, text) in cases {
            script(200, "application/json", body)
            let (error, _) = run("findEmail with \(body)", calls["findEmail domain"]!)
            guard case .httpError(let message, let status)? = error as? ZBError else {
                XCTFail("\(body): not an httpError: \(describe(error))")
                continue
            }
            XCTAssertEqual(status, 200, body)
            XCTAssertEqual(message, text, body)
        }
    }

    /// Standard section 3, download sniff: each marker of the HTML check
    /// (`<!DOCTYPE html`, `<html`, `<head`, `<body`) on its own, in a body
    /// served as text/csv, is an HTML page: every download refuses it with its
    /// status and writes no file.
    func testEveryHtmlSniffMarkerRefusesADownloadServedAsCsv() {
        defer { OfflineURLProtocol.lock.lock(); OfflineURLProtocol.scripted = nil; OfflineURLProtocol.lock.unlock() }
        let (sdk, warmup) = clients("html-marker-key")
        let downloads = everyCall(sdk, warmup).filter { $0.0.lowercased().contains("getfile") || $0.0.contains("download") }
        XCTAssertGreaterThanOrEqual(downloads.count, 10)
        var checked = 0
        for marker in ["<!DOCTYPE html>", "<html>", "<head>", "<body>"] {
            script(200, "text/csv", "email\nAccess denied by proxy \(marker)\n")
            for (name, call) in downloads {
                try? FileManager.default.removeItem(atPath: download)
                let (error, _) = run("\(marker) \(name)", call)
                checked += 1
                XCTAssertEqual((error as? ZBError)?.statusCode, 200, "\(marker) \(name): \(describe(error))")
                XCTAssertFalse(FileManager.default.fileExists(atPath: download), "\(marker) \(name) wrote a file")
            }
        }
        XCTAssertEqual(checked, 4 * downloads.count)
        try? FileManager.default.removeItem(atPath: download)
    }

    /// E2: the three dead-key spellings the API answers with on an HTTP 200,
    /// over every ZeroBounceSDK request method (the sendFile family of
    /// uploads included). Warmup is left out: its JSON calls take a 200 body
    /// as their result (open decision "Warmup errors by status only").
    func testADeadKeyOn200IsAnErrorOnEveryCall() {
        defer { OfflineURLProtocol.lock.lock(); OfflineURLProtocol.scripted = nil; OfflineURLProtocol.lock.unlock() }
        let (sdk, warmup) = clients("dead-key-sweep")
        var swept = 0
        for body in [#"{"error":"Invalid API key or your account ran out of credits"}"#,
                     #"{"error_message":"Invalid API key or your account ran out of credits"}"#,
                     #"{"Error":"Invalid API key or your account ran out of credits"}"#] {
            script(200, "application/json", body)
            for (name, call) in everyCall(sdk, warmup) where !name.hasPrefix("warmup") {
                swept += 1
                let (error, _) = run("\(name) with \(body)", call)
                XCTAssertEqual((error as? ZBError)?.statusCode, 200, "\(name) with \(body): \(describe(error))")
            }
        }
        XCTAssertGreaterThan(swept, 150)
    }

    /// Nested deeper than the strict-JSON scanner's limit: an error with
    /// status 200 on every call, not a crash.
    func testADeeplyNestedBodyIsAnErrorOnEveryCall() {
        defer { OfflineURLProtocol.lock.lock(); OfflineURLProtocol.scripted = nil; OfflineURLProtocol.lock.unlock() }
        let (sdk, warmup) = clients("depth-key")
        script(200, "application/json", String(repeating: "[", count: 200000))
        for (name, call) in everyCall(sdk, warmup) {
            let (error, _) = run(name, call)
            guard let error = error else {
                XCTFail("\(name): succeeded")
                continue
            }
            XCTAssertEqual((error as? ZBError)?.statusCode, 200, "\(name): \(describe(error))")
        }
    }

    /// Every spelling below is one the SDK does not generate, and one decode
    /// step (or layer) alone makes the key readable again: removing that step
    /// lets the text through. A NUL (%00, \u0000) does not end the search.
    func testEachDecodeStepOfTheRedactionCheckIsNeeded() {
        let key = #"fz a"b/c\d+e%f&g=h<i>j'k"#
        func percent(_ text: String, lower: Bool) -> String {
            text.utf8.map { String(format: lower ? "%%%02x" : "%%%02X", $0) }.joined()
        }
        func unicode(_ text: String) -> String {
            text.utf8.map { String(format: "\\u%04x", $0) }.joined()
        }
        var url4 = key
        for _ in 0..<4 { url4 = fuzzEncode(url4, 0) }
        let cases: [(String, String, String)] = [
            ("percent, upper-case hex", percent(key, lower: false), key),
            ("percent, lower-case hex", percent(key, lower: true), key),
            ("after invalid UTF-8", "%ff%fe%c3%28 [" + percent(key, lower: true), key),
            ("plus as space", fuzzEncode(fuzzEncode(key, 1), 0), key),
            ("\\u escapes", unicode(key), key),
            ("surrogate pair", #"k🔑y"#, "k\u{1F511}y"),
            ("four URL layers", url4, key),
            ("after %00", "bad %00 then " + percent(key, lower: false), key),
            ("after \\u0000", #"bad \u0000 then "# + unicode(key), key),
        ]
        for (what, spelling, secret) in cases {
            // Masked by a generated form or dropped whole: either way no
            // decoded view holds the secret.
            let result = ZeroBounceSDK.redacting([secret], in: "echo [\(spelling)] end")
            XCTAssertFalse(fuzzReadable(result, secret, 4), "\(what): \(result)")
        }
        // A \uXXXX escape for each UTF-8 sequence length: 2 bytes (U+00EA),
        // 3 bytes (U+20AC), and 4 bytes from a surrogate pair. Mixed-case hex
        // is decoded and the secret is masked in place.
        for (what, spelling, secret) in [
            ("\\u escape, 2-byte UTF-8", #"k\u00eAy"#, "k\u{EA}y"),
            ("\\u escape, 3-byte UTF-8", #"k\u20Acy"#, "k\u{20AC}y"),
            ("\\u surrogate pair, 4-byte UTF-8", #"k\uD83d\udD11y"#, "k\u{1F511}y"),
        ] {
            let result = ZeroBounceSDK.redacting([secret], in: "echo [\(spelling)] end")
            XCTAssertFalse(fuzzReadable(result, secret, 4), "\(what): \(result)")
            XCTAssertFalse(result.contains("k\\u"), what)
        }
        // The control: a NUL and escapes with no key behind them stay.
        let control = #"nothing secret %00 here \u0000 %41"#
        XCTAssertEqual(ZeroBounceSDK.redacting([key], in: control), control)
    }

    /// A %00 before the key, fully percent-encoded, at 400: every call drops
    /// the body.
    func testANulInTheBodyDoesNotEndTheRedactionCheck() {
        defer { OfflineURLProtocol.lock.lock(); OfflineURLProtocol.scripted = nil; OfflineURLProtocol.lock.unlock() }
        let key = #"fz a"b/c\d+e%f&g=h<i>j'k"#
        let encoded = key.utf8.map { String(format: "%%%02X", $0) }.joined()
        let (sdk, warmup) = clients(key)
        script(400, "text/plain", "bad %00 then " + encoded)
        for (name, call) in everyCall(sdk, warmup) {
            let (error, _) = run(name, call)
            guard let error = error else {
                XCTFail("\(name): succeeded")
                continue
            }
            XCTAssertEqual((error as? ZBError)?.statusCode, 400, "\(name): \(describe(error))")
            if let text = readableTexts(error).first(where: { fuzzReadable($0, key, 4) }) {
                XCTFail("\(name): \(text)")
            }
        }
    }
}

/// Behaviour fixes (iOS depth-first fix 1): an answer with no result in it,
/// the real `success` flag, and download padding. Each test fails on the
/// code before the fix.
extension TransportSafetyTests {
    private func scriptData(_ status: Int, _ contentType: String, _ body: Data) {
        OfflineURLProtocol.lock.lock()
        OfflineURLProtocol.scripted = (status, contentType, body)
        OfflineURLProtocol.lock.unlock()
    }

    private func clearScript() {
        OfflineURLProtocol.lock.lock()
        OfflineURLProtocol.scripted = nil
        OfflineURLProtocol.lock.unlock()
    }

    /// The calls whose answer is a ZBSendFileResponse.
    private func fileJobSends(_ sdk: ZeroBounceSDK, _ warmup: ZeroBounceWarmup) -> [(String, (@escaping Report) -> ())] {
        everyCall(sdk, warmup).filter {
            $0.0.hasPrefix("send") || $0.0.hasPrefix("scoringSend") || $0.0.contains("S3File") || $0.0.contains("SFTPFile")
        }
    }

    /// The other typed calls that read an answer with no result in it as an
    /// error: activity, score, file status, delete, batch, usage, finder,
    /// domain search and the deprecated guessFormat.
    private func resultCalls(_ sdk: ZeroBounceSDK, _ warmup: ZeroBounceWarmup) -> [(String, (@escaping Report) -> ())] {
        let names: Set<String> = [
            "getActivityData", "scoreEmail", "scoreEmailPost", "fileStatus", "scoringFileStatus", "deleteFile",
            "scoringDeleteFile", "emailFinderFileStatus", "emailFinderDeleteFile", "domainSearchFileStatus",
            "domainSearchDeleteFile", "validateBatch", "validateBatch options", "getApiUsage", "findEmail domain",
            "findEmail company", "findDomain domain", "findDomain company", "guessFormat",
        ]
        return everyCall(sdk, warmup).filter { names.contains($0.0) }
    }

    /// `{}`, a message-only body, and a message beside only nulls are an
    /// error with status 200 on the file-job sends and on every other typed
    /// call that reads a result; the API's text is kept.
    func testAnAnswerWithNoResultIsAnErrorWithStatus200() {
        defer { clearScript() }
        let (sdk, warmup) = clients("no-result-key")
        let sends = fileJobSends(sdk, warmup)
        let others = resultCalls(sdk, warmup)
        XCTAssertGreaterThanOrEqual(sends.count, 20)
        XCTAssertEqual(others.count, 19)
        let bodies: [(String, String?)] = [
            ("{}", nil), ("{ }", nil), ("{\n}", nil), ("{\t}", nil),
            (#"{"message":"m-text"}"#, "m-text"), (#"{"Message":"m-text"}"#, "m-text"),
            (#"{"error":"m-text"}"#, "m-text"), (#"{"error_message":"m-text"}"#, "m-text"),
            (#"{"Error":"m-text"}"#, "m-text"), (#"{"detail":"m-text"}"#, "m-text"),
            (#"{"message":"m-text","file_id":null,"file_name":null}"#, "m-text"),
            (#"{"message":"m-text","domain":null}"#, "m-text"),
            (#"{"success":null,"error":"Invalid API key"}"#, "Invalid API key"),
            (#"{"success":"maybe","message":"m-text"}"#, "m-text"),
            (#"{"success":null}"#, nil),
        ]
        for (body, text) in bodies {
            script(200, "application/json", body)
            for (name, call) in sends + others {
                let (error, _) = run("\(name) with \(body)", call)
                XCTAssertEqual((error as? ZBError)?.statusCode, 200, "\(name) with \(body): \(describe(error))")
                if let text = text {
                    XCTAssertTrue(describe(error).contains(text), "\(name) with \(body): \(describe(error))")
                }
            }
        }
    }

    /// An answer that has a result field in it stays a result, and so do the
    /// calls that do not read message-only.
    func testAnswersWithAResultFieldStayResults() {
        defer { clearScript() }
        let (sdk, warmup) = clients("has-result-key")
        let all = everyCall(sdk, warmup)
        func call(_ name: String) -> (@escaping Report) -> () { all.first { $0.0 == name }!.1 }
        for (name, body) in [
            ("getApiUsage", #"{"domain":null}"#),
            ("fileStatus", #"{"file_status":"Processing"}"#),
            ("scoringFileStatus", #"{"file_status":"Processing"}"#),
            ("getActivityData", #"{"found":false}"#),
            ("sendFile data", #"{"domain":null}"#),
            // The filters answer with a bare Message on success.
            ("addFilter", #"{"Message":"Filter added"}"#),
            ("deleteFilter", #"{"Message":"Filter deleted"}"#),
        ] {
            script(200, "application/json", body)
            let (error, _) = run("\(name) with \(body)", call(name))
            XCTAssertNil(error, "\(name) with \(body): \(describe(error))")
        }
        // Validate keeps its greylist Message.
        script(200, "application/json", #"{"Message":"Greylist validation still in progress, please try again later."}"#)
        let (greylist, _) = run("validate greylist", call("validate"))
        XCTAssertNil(greylist, describe(greylist))
        // A real success flag of 1, "1" and "true" decodes on the file jobs.
        for flag in ["1", #""1""#, #""true""#, #""TRUE ""#, "true"] {
            script(200, "application/json", #"{"success":\#(flag),"file_id":"f1","file_name":"a.csv"}"#)
            for name in ["sendFile data", "scoringSendFile data", "deleteFile", "fileStatus"] {
                let (error, _) = run("\(name) with success \(flag)", call(name))
                XCTAssertNil(error, "\(name) with success \(flag): \(describe(error))")
            }
        }
    }

    /// A `success` that is not a real flag keeps the dead-key rule on every
    /// call, the filters, Inbox Placement and the list evaluator included.
    func testASuccessThatIsNotAFlagKeepsTheDeadKeyRule() {
        defer { clearScript() }
        let (sdk, warmup) = clients("not-a-flag-key")
        var swept = 0
        for flag in ["null", #""""#, #""maybe""#, "[]", "{}", "2", "0.4"] {
            for key in ["error", "error_message", "Error"] {
                let body = #"{"success":\#(flag),"\#(key)":"Invalid API key or your account ran out of credits"}"#
                script(200, "application/json", body)
                for (name, call) in everyCall(sdk, warmup) where !name.hasPrefix("warmup") {
                    swept += 1
                    let (error, _) = run("\(name) with \(body)", call)
                    XCTAssertEqual((error as? ZBError)?.statusCode, 200, "\(name) with \(body): \(describe(error))")
                }
            }
        }
        XCTAssertGreaterThan(swept, 1000)
    }

    /// The real flags: a boolean, 0 or 1, and "true", "false", "0", "1" in any
    /// case, trimmed. Only the false ones are a failure; the rest are not a
    /// flag at all.
    func testTheSuccessFlag() throws {
        for (json, flag) in [
            ("true", true), ("false", false), ("1", true), ("0", false), ("1.0", true),
            (#""true""#, true), (#""TRUE""#, true), (#"" True ""#, true), (#""1""#, true), (#"" 1\n""#, true),
            (#""false""#, false), (#"" False ""#, false), (#""FALSE""#, false), (#""0""#, false), (#"" 0 ""#, false),
        ] as [(String, Bool)] {
            let body = Data(#"{"success":\#(json)}"#.utf8)
            XCTAssertEqual(ZBError.successMeansFailure(body), !flag, json)
            XCTAssertFalse(ZBError.errorOnlyBody(Data(#"{"success":\#(json),"error":"e"}"#.utf8)), json)
        }
        for json in ["null", #""""#, #""maybe""#, "[]", "{}", "2", "-1", "0.4", #""2""#, #""yes""#, #""  ""#] {
            let body = Data(#"{"success":\#(json)}"#.utf8)
            XCTAssertFalse(ZBError.successMeansFailure(body), json)
            XCTAssertTrue(ZBError.errorOnlyBody(Data(#"{"success":\#(json),"error":"e"}"#.utf8)), json)
            XCTAssertNotNil(ZBError.messageOnlyFailure(Data(#"{"success":\#(json),"message":"m"}"#.utf8), statusCode: 200), json)
            // Not a result field either.
            XCTAssertNotNil(ZBError.messageOnlyFailure(body, statusCode: 200), json)
        }
        XCTAssertNil(ZBError.messageOnlyFailure(Data(#"{"success":1,"message":"m"}"#.utf8), statusCode: 200))
        let decoder = JSONDecoder()
        for json in ["1", #""1""#, #""true""#, "true"] {
            let sent = try decoder.decode(ZBSendFileResponse.self, from: Data(#"{"success":\#(json),"file_id":"f"}"#.utf8))
            XCTAssertEqual(sent.success, true, json)
            let deleted = try decoder.decode(ZBDeleteFileResponse.self, from: Data(#"{"success":\#(json),"file_id":"f"}"#.utf8))
            XCTAssertEqual(deleted.success, true, json)
            let status = try decoder.decode(ZBFileStatusResponse.self, from: Data(#"{"success":\#(json),"file_id":"f"}"#.utf8))
            XCTAssertTrue(status.success, json)
        }
        for json in ["0", #""0""#, #"" False ""#, "false"] {
            let sent = try decoder.decode(ZBSendFileResponse.self, from: Data(#"{"success":\#(json),"file_id":"f"}"#.utf8))
            XCTAssertEqual(sent.success, false, json)
        }
        let absent = try decoder.decode(ZBSendFileResponse.self, from: Data(#"{"success":null,"file_id":"f"}"#.utf8))
        XCTAssertNil(absent.success)
        for json in [#""maybe""#, "2", "0.4", "[]", "{}"] {
            XCTAssertThrowsError(try decoder.decode(ZBSendFileResponse.self, from: Data(#"{"success":\#(json),"file_id":"f"}"#.utf8)), json)
        }
    }

    /// `"success": "0"` and `" False "` are a failure on the calls too.
    func testAStringFalseIsAFailureOnEveryCall() {
        defer { clearScript() }
        let (sdk, warmup) = clients("string-false-key")
        for flag in [#""0""#, #"" False ""#, "0", "false"] {
            script(200, "application/json", #"{"success":\#(flag),"message":"File cannot be found."}"#)
            for (name, call) in everyCall(sdk, warmup) where !name.hasPrefix("warmup") {
                let (error, _) = run("\(name) with \(flag)", call)
                XCTAssertEqual((error as? ZBError)?.statusCode, 200, "\(name) with \(flag): \(describe(error))")
            }
        }
    }

    // MARK: Downloads

    private typealias DownloadReport = (Error?, Data?) -> ()

    /// The eight downloads (ten calls), each reporting its error or the
    /// bytes it saved.
    private func downloadCalls(_ sdk: ZeroBounceSDK, _ warmup: ZeroBounceWarmup) -> [(String, (@escaping DownloadReport) -> ())] {
        let path = download
        func saved(_ done: @escaping DownloadReport) -> (ZeroBounceSDK.ZBResult<ZBGetFileResponse>) -> () {
            { result in
                switch result {
                case .Success(let response):
                    done(nil, response.localFilePath.flatMap { try? Data(contentsOf: URL(fileURLWithPath: $0)) })
                case .Failure(let error):
                    done(error, nil)
                }
            }
        }
        return [
            ("getFile", { done in sdk.getFile(fileId: "f", completion: saved(done)) }),
            ("getFile options", { done in sdk.getFile(fileId: "f", options: ZBGetFileOptions(), completion: saved(done)) }),
            ("scoringGetFile", { done in sdk.scoringGetFile(fileId: "f", completion: saved(done)) }),
            ("scoringGetFile options", { done in
                sdk.scoringGetFile(fileId: "f", options: ZBGetFileOptions(), completion: saved(done))
            }),
            ("getFileStreaming", { done in sdk.getFileStreaming(fileId: "f", downloadPath: path, completion: saved(done)) }),
            ("scoringGetFileStreaming", { done in
                sdk.scoringGetFileStreaming(fileId: "f", downloadPath: path, completion: saved(done))
            }),
            ("emailFinderGetFile", { done in sdk.emailFinderGetFile(fileId: "f", downloadPath: path, completion: saved(done)) }),
            ("domainSearchGetFile", { done in sdk.domainSearchGetFile(fileId: "f", downloadPath: path, completion: saved(done)) }),
            ("warmup downloadSeeds", { done in
                warmup.downloadSeeds { result in
                    switch result {
                    case .Success(let text): done(nil, Data(text.utf8))
                    case .Failure(let error): done(error, nil)
                    }
                }
            }),
            ("warmup downloadStatistics", { done in
                warmup.downloadStatistics(cFrom: "s@example.com") { result in
                    switch result {
                    case .Success(let text): done(nil, Data(text.utf8))
                    case .Failure(let error): done(error, nil)
                    }
                }
            }),
        ]
    }

    private func runDownload(_ name: String, _ call: (@escaping DownloadReport) -> ()) -> (Error?, Data?) {
        var reported: (Error?, Data?) = (nil, nil)
        let done = expectation(description: name)
        call { error, data in
            reported = (error, data)
            done.fulfill()
        }
        wait(for: [done], timeout: 10)
        return reported
    }

    /// Padding (spaces, tabs, CR, LF, vertical tab, form feed, a BOM,
    /// U+00A0), however long, before a JSON object or array or an HTML page,
    /// or with nothing after it, is an error with status 200 and no file, on
    /// all eight downloads; the file already there stays.
    func testPaddingDoesNotHideAnErrorFromAnyDownload() throws {
        defer { clearScript() }
        let (sdk, warmup) = clients("padding-key")
        let calls = downloadCalls(sdk, warmup)
        XCTAssertEqual(calls.count, 10)
        let pathBased: Set<String> = ["getFileStreaming", "scoringGetFileStreaming", "emailFinderGetFile", "domainSearchGetFile"]
        let bom = Data([0xEF, 0xBB, 0xBF])
        let nbsp = Data([0xC2, 0xA0])
        func repeated(_ unit: Data, _ count: Int) -> Data {
            var out = Data()
            for _ in 0..<count { out += unit }
            return out
        }
        let json = Data(#"{"message":"File not found"}"#.utf8)
        let html = Data("<html><title>Blocked</title></html>".utf8)
        // A character cut by the 4096-byte probe: "é" is bytes 4095 and 4096.
        let cut = Data("<html>".utf8) + Data(repeating: 0x61, count: 4089) + Data("é and more text".utf8)
        let bodies: [(String, Data)] = [
            ("64 spaces then JSON", repeated(Data(" ".utf8), 64) + json),
            ("100 spaces then JSON", repeated(Data(" ".utf8), 100) + json),
            ("5000 spaces then JSON", repeated(Data(" ".utf8), 5000) + json),
            ("BOM then JSON", bom + json),
            ("BOMs then JSON", repeated(bom, 2000) + json),
            ("NBSP then JSON", nbsp + json),
            ("3000 NBSP then JSON", repeated(nbsp, 3000) + json),
            ("mixed padding then JSON", Data(" \t\r\n\u{0B}\u{0C}".utf8) + bom + nbsp + Data(" \n".utf8) + json),
            ("padding then JSON array", repeated(Data(" ".utf8), 5000) + Data("[1,2,3]".utf8)),
            ("5000 spaces then html", repeated(Data(" ".utf8), 5000) + html),
            ("3000 NBSP then html", repeated(nbsp, 3000) + html),
            ("a character cut at byte 4096", cut),
            ("3000 spaces only", repeated(Data(" ".utf8), 3000)),
            ("BOMs only", repeated(bom, 3000)),
            ("NBSP only", repeated(nbsp, 3000)),
            ("a BOM only", bom),
        ]
        for (what, body) in bodies {
            scriptData(200, "text/csv", body)
            for (name, call) in calls {
                try Data("OLD".utf8).write(to: URL(fileURLWithPath: download))
                let (error, data) = runDownload("\(what) \(name)", call)
                XCTAssertEqual((error as? ZBError)?.statusCode, 200, "\(what) \(name): \(describe(error)) \(data?.count ?? -1)")
                if pathBased.contains(name) {
                    XCTAssertEqual(try? Data(contentsOf: URL(fileURLWithPath: download)), Data("OLD".utf8), "\(what) \(name) changed the file")
                }
            }
        }
        try? FileManager.default.removeItem(atPath: download)
    }

    /// A real CSV is kept, byte for byte: one that starts with "[tag]", one
    /// behind 3000 spaces (the spaces stay), one behind a BOM, and one that
    /// is not UTF-8. The in-memory getFile does not drop the BOM or refuse
    /// the bytes.
    func testACsvIsSavedUnchangedOnEveryDownload() throws {
        defer { clearScript() }
        let (sdk, warmup) = clients("csv-key")
        let calls = downloadCalls(sdk, warmup)
        let bodies: [(String, Data)] = [
            ("starts with [tag]", Data("[tag],b\n1,2\n".utf8)),
            ("3000 spaces then CSV", Data(String(repeating: " ", count: 3000).utf8) + Data("email\na@b.c\n".utf8)),
            ("BOM then CSV", Data([0xEF, 0xBB, 0xBF]) + Data("email\na@b.c\n".utf8)),
            ("not UTF-8", Data("email\n".utf8) + Data([0xE9, 0xFF, 0xFE]) + Data("\n".utf8)),
        ]
        for (what, body) in bodies {
            scriptData(200, "text/csv", body)
            for (name, call) in calls {
                try? FileManager.default.removeItem(atPath: download)
                let (error, data) = runDownload("\(what) \(name)", call)
                XCTAssertNil(error, "\(what) \(name): \(describe(error))")
                if name.hasPrefix("warmup") {
                    // Warmup hands back text: a byte that is not UTF-8 reads
                    // as U+FFFD, everything else is the body.
                    XCTAssertEqual(data, Data(String(decoding: body, as: UTF8.self).utf8), "\(what) \(name)")
                } else {
                    XCTAssertEqual(data, body, "\(what) \(name)")
                }
            }
        }
        try? FileManager.default.removeItem(atPath: download)
        let saved = NSSearchPathForDirectoriesInDomains(.documentDirectory, .userDomainMask, true).first.map {
            ($0 as NSString).appendingPathComponent("SavedFiles/file_f.csv")
        }
        if let saved = saved { try? FileManager.default.removeItem(atPath: saved) }
        // getFile saves under the file id and the name the server suggests.
        let savedByGetFile = NSSearchPathForDirectoriesInDomains(.documentDirectory, .userDomainMask, true).first.map {
            ($0 as NSString).appendingPathComponent("SavedFiles/file_f_getfile")
        }
        if let savedByGetFile = savedByGetFile { try? FileManager.default.removeItem(atPath: savedByGetFile) }
    }

    /// A JSON error longer than the streaming probe is still the fixed
    /// sentence, never a truncated body.
    func testALongJsonErrorStaysTheFixedSentenceOnTheStreamingDownloads() {
        defer { clearScript() }
        let (sdk, warmup) = clients("long-json-key")
        let body = #"{"message":"\#(String(repeating: "x", count: 6000))"}"#
        for pad in ["", String(repeating: " ", count: 5000)] {
            scriptData(200, "text/csv", Data((pad + body).utf8))
            for (name, call) in downloadCalls(sdk, warmup) where name.hasSuffix("Streaming") {
                let (error, _) = runDownload("\(name) padded \(pad.count)", call)
                XCTAssertEqual((error as? ZBError)?.statusCode, 200, "\(name): \(describe(error))")
                XCTAssertEqual(describe(error), "ZeroBounce returned a JSON error response that is too long to show.", name)
            }
        }
    }

    /// The HTML sniff is not narrowed: a `<html`, `<head` or `<body` tag in
    /// the first 2000 characters after the padding is HTML.
    func testTheHtmlSniffStillSeesTheFirst2000CharactersAfterThePadding() {
        defer { clearScript() }
        let (sdk, warmup) = clients("sniff-key")
        let padding = String(repeating: " ", count: 3000)
        for marker in ["<!DOCTYPE html>", "<html>", "<head>", "<body>"] {
            scriptData(200, "text/csv", Data((padding + "email\n" + String(repeating: "a", count: 1900) + marker).utf8))
            for (name, call) in downloadCalls(sdk, warmup) {
                let (error, _) = runDownload("\(marker) \(name)", call)
                XCTAssertEqual((error as? ZBError)?.statusCode, 200, "\(marker) \(name): \(describe(error))")
            }
        }
    }

    /// A gzip-decoded body is never compared with Content-Length: the
    /// compressed-body exception in cutShortError stays.
    func testACompressedBodyIsNotComparedWithContentLength() throws {
        let url = URL(string: "https://example.com/x")!
        let gzip = HTTPURLResponse(url: url, statusCode: 200, httpVersion: "HTTP/1.1", headerFields: [
            "Content-Length": "20", "Content-Encoding": "gzip",
        ])
        XCTAssertNil(ZeroBounceSDK.cutShortError(gzip, received: 100))
        XCTAssertNil(ZeroBounceSDK.cutShortError(gzip, received: 5))
        let plain = HTTPURLResponse(url: url, statusCode: 200, httpVersion: "HTTP/1.1", headerFields: ["Content-Length": "20"])
        XCTAssertNotNil(ZeroBounceSDK.cutShortError(plain, received: 5))
        XCTAssertNil(ZeroBounceSDK.cutShortError(plain, received: 20))
    }
}

/// Behaviour fixes (iOS depth-first fix 2): the saved name of a getfile
/// download, the file status shape, URL builders that do not crash, and
/// download paths that cannot be written.
extension TransportSafetyTests {
    private typealias FileDone = (ZeroBounceSDK.ZBResult<ZBGetFileResponse>) -> ()

    private func scriptFile(_ body: Data, disposition: String? = nil) {
        OfflineURLProtocol.lock.lock()
        OfflineURLProtocol.scripted = (200, "text/csv", body)
        OfflineURLProtocol.scriptedHeaders = disposition.map { ["Content-Disposition": $0] } ?? [:]
        OfflineURLProtocol.lock.unlock()
    }

    private func clearFileScript() {
        OfflineURLProtocol.lock.lock()
        OfflineURLProtocol.scripted = nil
        OfflineURLProtocol.scriptedHeaders = [:]
        OfflineURLProtocol.records = []
        OfflineURLProtocol.lock.unlock()
    }

    private func recordedRequests() -> Int {
        OfflineURLProtocol.lock.lock()
        defer { OfflineURLProtocol.lock.unlock() }
        return OfflineURLProtocol.records.count
    }

    private func fixDescribe(_ error: Error?) -> String {
        guard let error = error else { return "succeeded" }
        return (error as? LocalizedError)?.errorDescription ?? "\(error)"
    }

    /// The four in-memory getfile calls.
    private func getFileKinds(_ sdk: ZeroBounceSDK) -> [(String, (String, @escaping FileDone) -> ())] {
        [
            ("getFile", { id, done in sdk.getFile(fileId: id, completion: done) }),
            ("getFile options", { id, done in sdk.getFile(fileId: id, options: ZBGetFileOptions(), completion: done) }),
            ("scoringGetFile", { id, done in sdk.scoringGetFile(fileId: id, completion: done) }),
            ("scoringGetFile options", { id, done in
                sdk.scoringGetFile(fileId: id, options: ZBGetFileOptions(), completion: done)
            }),
        ]
    }

    /// The four calls that write to a path the caller gives.
    private func pathCalls(_ sdk: ZeroBounceSDK) -> [(String, (String, @escaping FileDone) -> ())] {
        [
            ("getFileStreaming", { path, done in sdk.getFileStreaming(fileId: "f", downloadPath: path, completion: done) }),
            ("scoringGetFileStreaming", { path, done in
                sdk.scoringGetFileStreaming(fileId: "f", downloadPath: path, completion: done)
            }),
            ("emailFinderGetFile", { path, done in sdk.emailFinderGetFile(fileId: "f", downloadPath: path, completion: done) }),
            ("domainSearchGetFile", { path, done in sdk.domainSearchGetFile(fileId: "f", downloadPath: path, completion: done) }),
        ]
    }

    private func finish(_ name: String, _ call: (@escaping FileDone) -> ()) -> (Error?, String?) {
        var out: (Error?, String?) = (nil, nil)
        let done = expectation(description: name)
        call { result in
            switch result {
            case .Success(let response): out = (nil, response.localFilePath)
            case .Failure(let error): out = (error, nil)
            }
            done.fulfill()
        }
        wait(for: [done], timeout: 10)
        return out
    }

    private func scratchDirectory() throws -> String {
        let dir = NSTemporaryDirectory() + "zb-fix2-\(UUID().uuidString)"
        try FileManager.default.createDirectory(atPath: dir, withIntermediateDirectories: true)
        return dir
    }

    private func permissions(_ path: String) -> Int? {
        guard let attributes = try? FileManager.default.attributesOfItem(atPath: path),
              let mode = attributes[.posixPermissions] as? NSNumber else { return nil }
        return mode.intValue & 0o777
    }

    private func scriptJson(_ body: String) {
        OfflineURLProtocol.lock.lock()
        OfflineURLProtocol.scripted = (200, "application/json", Data(body.utf8))
        OfflineURLProtocol.scriptedHeaders = [:]
        OfflineURLProtocol.lock.unlock()
    }

    // MARK: getfile names

    /// The saved name carries the file id, with or without a
    /// Content-Disposition, so two jobs never share `SavedFiles/getfile` or a
    /// server filename; only the last component of the server's name is kept.
    func testGetFileSavesUnderTheFileIdSoTwoJobsNeverShareAFile() {
        defer { clearFileScript() }
        let (sdk, _) = clients("save-name-key")
        let dispositions: [String?] = [
            nil,
            #"attachment; filename="results.csv""#,
            #"attachment; filename="a/b/results.csv""#,
        ]
        var written: [String] = []
        defer { written.forEach { try? FileManager.default.removeItem(atPath: $0) } }
        for disposition in dispositions {
            for (name, call) in getFileKinds(sdk) {
                var paths: [String] = []
                for suffix in ["one", "two"] {
                    let id = "job-\(name.replacingOccurrences(of: " ", with: "-"))-\(suffix)-\(UUID().uuidString.prefix(8))"
                    let body = Data("rows for \(id)\n".utf8)
                    scriptFile(body, disposition: disposition)
                    let (error, path) = finish("\(name) \(id)") { call(id, $0) }
                    XCTAssertNil(error, "\(name) \(id): \(fixDescribe(error))")
                    guard let path = path else { continue }
                    written.append(path)
                    paths.append(path)
                    XCTAssertTrue((path as NSString).lastPathComponent.contains(id), "\(name): \(path)")
                    XCTAssertTrue((path as NSString).deletingLastPathComponent.hasSuffix("/SavedFiles"), "\(name): \(path)")
                    XCTAssertEqual(try? Data(contentsOf: URL(fileURLWithPath: path)), body, "\(name): \(path)")
                    if disposition?.contains("results.csv") == true {
                        XCTAssertTrue(path.hasSuffix("_results.csv"), "\(name): \(path)")
                    }
                }
                XCTAssertEqual(Set(paths).count, 2, "\(name) \(disposition ?? "no disposition"): two jobs shared \(paths)")
            }
        }
    }

    /// The name itself: the file id in every case, one path component, and
    /// the `file_<id>.csv` form for a server that suggests nothing usable.
    func testSavedFileNameIsOnePathComponentWithTheFileId() {
        XCTAssertEqual(ZeroBounceSDK.savedFileName(fileId: "abc", suggested: "getfile"), "file_abc_getfile")
        XCTAssertEqual(ZeroBounceSDK.savedFileName(fileId: "abc", suggested: "results.csv"), "file_abc_results.csv")
        XCTAssertEqual(ZeroBounceSDK.savedFileName(fileId: "abc", suggested: "../../x.csv"), "file_abc_x.csv")
        XCTAssertEqual(ZeroBounceSDK.savedFileName(fileId: "abc", suggested: "a/b/c.csv"), "file_abc_c.csv")
        XCTAssertEqual(ZeroBounceSDK.savedFileName(fileId: "abc", suggested: "a\\b\\c.csv"), "file_abc_c.csv")
        XCTAssertEqual(ZeroBounceSDK.savedFileName(fileId: "abc", suggested: ""), "file_abc.csv")
        XCTAssertEqual(ZeroBounceSDK.savedFileName(fileId: "abc", suggested: ".."), "file_abc.csv")
        XCTAssertEqual(ZeroBounceSDK.savedFileName(fileId: "abc", suggested: "/"), "file_abc.csv")
        for id in ["../x", "a/b", "..\\x", "/"] {
            for suggested in ["r.csv", "", "../r.csv"] {
                let name = ZeroBounceSDK.savedFileName(fileId: id, suggested: suggested)
                XCTAssertEqual((name as NSString).lastPathComponent, name, "\(id) \(suggested)")
                XCTAssertFalse(name.contains("/") || name.contains("\\"), "\(id) \(suggested): \(name)")
                XCTAssertTrue(name.hasPrefix("file_"), name)
            }
        }
    }

    // MARK: File status

    /// A file status body needs one non-null known field or a real `success`
    /// flag; `{"foo":1}` and `{"":""}` have none.
    func testFileStatusModelNeedsAKnownField() throws {
        let decoder = JSONDecoder()
        for body in [
            #"{"foo":1}"#, #"{"":""}"#, "{}", #"{"success":null}"#, #"{"file_status":null}"#,
            #"{"file_id":null,"file_name":null,"upload_date":null,"file_phase_2_status":null,"complete_percentage":null,"error_reason":null,"return_url":null}"#,
            #"{"message":"x","foo":1}"#, #"{"File_Status":"Complete"}"#,
        ] {
            XCTAssertThrowsError(try decoder.decode(ZBFileStatusResponse.self, from: Data(body.utf8)), body)
        }
        // A present success that is not a real flag throws; it is not false.
        for flag in [#""maybe""#, "2", "0.4", "[]", "{}"] {
            XCTAssertThrowsError(try decoder.decode(ZBFileStatusResponse.self, from: Data(#"{"success":\#(flag)}"#.utf8)), flag)
            XCTAssertThrowsError(try decoder.decode(ZBFileStatusResponse.self, from: Data(#"{"success":\#(flag),"file_id":"f"}"#.utf8)), flag)
        }
        for body in [
            #"{"file_status":"Processing"}"#, #"{"success":true}"#, #"{"success":"True"}"#, #"{"success":1}"#,
            #"{"file_id":"f"}"#, #"{"file_name":"f.csv"}"#, #"{"upload_date":"2023-04-28T15:25:41Z"}"#,
            #"{"file_phase_2_status":"N/A"}"#, #"{"complete_percentage":"100%"}"#, #"{"error_reason":"bad file"}"#,
            #"{"return_url":"https://example.com/done"}"#, #"{"file_status":""}"#,
            #"{"foo":1,"file_status":"Complete"}"#,
        ] {
            XCTAssertNoThrow(try decoder.decode(ZBFileStatusResponse.self, from: Data(body.utf8)), body)
        }
        XCTAssertEqual(try decoder.decode(ZBFileStatusResponse.self, from: Data(#"{"file_status":"Processing"}"#.utf8)).fileStatus, "Processing")
        XCTAssertFalse(try decoder.decode(ZBFileStatusResponse.self, from: Data(#"{"file_status":"Processing"}"#.utf8)).success)
        XCTAssertTrue(try decoder.decode(ZBFileStatusResponse.self, from: Data(#"{"success":true}"#.utf8)).success)
    }

    /// On the four calls that read a file status: `{"foo":1}` and `{"":""}`
    /// are an API error with status 200; `{"file_status":"Processing"}` and
    /// `{"success":true}` are results.
    func testFileStatusCallsRejectABodyWithNoKnownField() {
        defer { clearFileScript() }
        let (sdk, warmup) = clients("file-status-key")
        let calls = Dictionary(uniqueKeysWithValues: everyCall(sdk, warmup))
        for name in ["fileStatus", "scoringFileStatus", "emailFinderFileStatus", "domainSearchFileStatus"] {
            for body in [#"{"foo":1}"#, #"{"":""}"#] {
                scriptJson(body)
                let (error, _) = run("\(name) \(body)", calls[name]!)
                guard let failure = error as? ZBError, case .httpError(_, let status) = failure else {
                    XCTFail("\(name) \(body): \(fixDescribe(error))")
                    continue
                }
                XCTAssertEqual(status, 200, "\(name) \(body)")
            }
            for body in [#"{"file_status":"Processing"}"#, #"{"success":true}"#] {
                scriptJson(body)
                let (error, _) = run("\(name) \(body)", calls[name]!)
                XCTAssertNil(error, "\(name) \(body): \(fixDescribe(error))")
            }
        }
    }

    // MARK: URL builders

    /// A base URL that does not make a URL ends the call with
    /// `invalidEndpoint` or the refusal of the base URL; it does not crash the process, whatever the call.
    func testAnUnbuildableBaseUrlIsInvalidEndpointNotACrash() {
        defer { clearFileScript() }
        let (sdk, warmup) = clients("bad-base-key")
        sdk.apiBaseUrl = "https://[::1"
        sdk.bulkApiBaseUrl = "https://[::1"
        sdk.bulkApiRootUrl = "https://[::1"
        sdk.inboxPlacementBaseUrl = "https://[::1"
        let names: Set<String> = [
            "validate", "validateBatch", "validateBatch options", "getCredits", "getApiUsage", "getActivityData",
            "scoreEmail", "fileStatus", "scoringFileStatus", "deleteFile", "emailFinderFileStatus",
            "emailFinderDeleteFile", "domainSearchFileStatus", "findEmail domain", "findDomain domain",
        ]
        let calls = everyCall(sdk, warmup).filter { names.contains($0.0) }
        XCTAssertGreaterThanOrEqual(calls.count, 15)
        for (name, call) in calls {
            let (error, records) = run(name, call)
            XCTAssertTrue(records.isEmpty, "\(name) sent a request")
            guard let failure = error as? ZBError else {
                XCTFail("\(name): \(fixDescribe(error))")
                continue
            }
            if case .invalidEndpoint = failure { continue }
            // An unclosed bracket is refused up front, before a URL is built.
            if case .decodeError(let messages) = failure, messages == [ZeroBounceSDK.refusedUrlText] { continue }
            XCTFail("\(name): \(failure)")
        }
    }

    // MARK: Download paths

    /// An empty path, a trailing separator and an existing directory (a
    /// symlink to one included) are refused before anything is sent, and the
    /// directory is left alone.
    func testADownloadPathThatCannotBeWrittenIsRefusedBeforeSending() throws {
        defer { clearFileScript() }
        let (sdk, _) = clients("refuse-path-key")
        let dir = try scratchDirectory()
        defer { try? FileManager.default.removeItem(atPath: dir) }
        let folder = dir + "/folder"
        try FileManager.default.createDirectory(atPath: folder, withIntermediateDirectories: true)
        try Data("keep".utf8).write(to: URL(fileURLWithPath: folder + "/inside.csv"))
        let link = dir + "/link-to-folder"
        try FileManager.default.createSymbolicLink(atPath: link, withDestinationPath: folder)
        // `.` and `..` after a folder that is not there name a directory too.
        let paths = [
            "", "   ", dir + "/new.csv/", folder, folder + "/", link, link + "/", dir + "/.", dir + "/..",
            dir + "/missing/.", dir + "/missing/..", dir + "/missing/../..", "missing/..", ".", "..",
        ]
        for (name, call) in pathCalls(sdk) {
            for path in paths {
                scriptFile(Data("email\na@b.c\n".utf8))
                OfflineURLProtocol.lock.lock()
                OfflineURLProtocol.records = []
                OfflineURLProtocol.lock.unlock()
                let (error, saved) = finish("\(name) '\(path)'") { call(path, $0) }
                XCTAssertNil(saved, "\(name) '\(path)'")
                guard let failure = error as? ZBError, case .decodeError = failure else {
                    XCTFail("\(name) '\(path)': \(fixDescribe(error))")
                    continue
                }
                XCTAssertEqual(recordedRequests(), 0, "\(name) '\(path)' sent a request")
            }
        }
        var isDirectory: ObjCBool = false
        XCTAssertTrue(FileManager.default.fileExists(atPath: folder, isDirectory: &isDirectory) && isDirectory.boolValue)
        XCTAssertEqual(try Data(contentsOf: URL(fileURLWithPath: folder + "/inside.csv")), Data("keep".utf8))
        XCTAssertEqual((try? FileManager.default.destinationOfSymbolicLink(atPath: link)), folder)
        XCTAssertNil(try? FileManager.default.destinationOfSymbolicLink(atPath: folder))
    }

    /// A symlink at the path is written through, not replaced by a regular
    /// file (a dangling one included), and a file that is replaced keeps its
    /// permissions.
    func testADownloadIsWrittenThroughASymlinkAndKeepsPermissions() throws {
        defer { clearFileScript() }
        let (sdk, _) = clients("symlink-key")
        let dir = try scratchDirectory()
        defer { try? FileManager.default.removeItem(atPath: dir) }
        let body = Data("email\na@b.c\n".utf8)
        for (name, call) in pathCalls(sdk) {
            // A relative link, an absolute one, and a chain of two.
            let target = "\(dir)/\(name)-target.csv"
            try Data("OLD".utf8).write(to: URL(fileURLWithPath: target))
            try FileManager.default.setAttributes([.posixPermissions: 0o640], ofItemAtPath: target)
            let relative = "\(dir)/\(name)-relative.csv"
            let absolute = "\(dir)/\(name)-absolute.csv"
            let chain = "\(dir)/\(name)-chain.csv"
            try FileManager.default.createSymbolicLink(atPath: relative, withDestinationPath: "\(name)-target.csv")
            try FileManager.default.createSymbolicLink(atPath: absolute, withDestinationPath: target)
            try FileManager.default.createSymbolicLink(atPath: chain, withDestinationPath: "\(name)-relative.csv")
            for link in [relative, absolute, chain] {
                try Data("OLD".utf8).write(to: URL(fileURLWithPath: target))
                scriptFile(body)
                let (error, saved) = finish("\(name) \(link)") { call(link, $0) }
                XCTAssertNil(error, "\(name) \(link): \(fixDescribe(error))")
                XCTAssertEqual(saved, link, "\(name) \(link)")
                XCTAssertNotNil(try? FileManager.default.destinationOfSymbolicLink(atPath: link), "\(name): \(link) is no longer a symlink")
                XCTAssertEqual(try? Data(contentsOf: URL(fileURLWithPath: target)), body, "\(name) \(link): the target was not written")
                XCTAssertEqual(permissions(target), 0o640, "\(name) \(link)")
            }
            // A link to a file that is not there yet creates it.
            let created = "\(dir)/\(name)-created.csv"
            let dangling = "\(dir)/\(name)-dangling.csv"
            try FileManager.default.createSymbolicLink(atPath: dangling, withDestinationPath: "\(name)-created.csv")
            scriptFile(body)
            let (error, _) = finish("\(name) dangling") { call(dangling, $0) }
            XCTAssertNil(error, "\(name) dangling: \(fixDescribe(error))")
            XCTAssertNotNil(try? FileManager.default.destinationOfSymbolicLink(atPath: dangling), "\(name): the dangling link was replaced")
            XCTAssertEqual(try? Data(contentsOf: URL(fileURLWithPath: created)), body, "\(name) dangling")
            // A plain file that is replaced keeps its mode.
            for mode in [0o600, 0o664, 0o444] {
                let plain = "\(dir)/\(name)-plain-\(String(mode, radix: 8)).csv"
                try Data("OLD".utf8).write(to: URL(fileURLWithPath: plain))
                try FileManager.default.setAttributes([.posixPermissions: mode], ofItemAtPath: plain)
                scriptFile(body)
                let (plainError, _) = finish("\(name) \(plain)") { call(plain, $0) }
                XCTAssertNil(plainError, "\(name) \(plain): \(fixDescribe(plainError))")
                XCTAssertEqual(try? Data(contentsOf: URL(fileURLWithPath: plain)), body, "\(name) \(plain)")
                XCTAssertEqual(permissions(plain), mode, "\(name) \(plain)")
                try FileManager.default.setAttributes([.posixPermissions: 0o644], ofItemAtPath: plain)
            }
        }
    }

    // MARK: Fix 3 behaviour

    /// `message(from:)` reads the keys in the order `messageOnlyFailure`
    /// does, so the two never show different text for one body.
    func testMessageFromReadsTheKeysInTheOrderMessageOnlyFailureDoes() {
        let order = ["Message", "message", "error", "error_message", "Error", "detail"]
        for first in 0..<order.count {
            var pairs: [String] = []
            for key in order[first...] { pairs.append(#""\#(key)":"text-\#(key)""#) }
            // Shuffle the written order: the read order is what counts.
            let body = Data("{\(pairs.reversed().joined(separator: ","))}".utf8)
            let expected = "text-\(order[first])"
            XCTAssertEqual(ZBError.message(from: body, statusCode: 200), expected)
            XCTAssertEqual(ZBError.messageOnlyFailure(body, statusCode: 200)?.errorDescription, expected)
        }
        // "detail" is read too, and a blank value is skipped.
        XCTAssertEqual(ZBError.message(from: Data(#"{"detail":"d-text"}"#.utf8), statusCode: 200), "d-text")
        XCTAssertEqual(ZBError.message(from: Data(#"{"Message":"  ","error":"e-text"}"#.utf8), statusCode: 200), "e-text")
    }

    /// A `{` or `[` body that does not parse is "too long to show" when its
    /// raw bytes fill the probe window, whatever it trims to, and shows as
    /// it is when it is short and complete.
    func testAnUnparseableJsonBodyThatFillsTheProbeWindowIsTooLongToShow() {
        let tooLong = "ZeroBounce returned a JSON error response that is too long to show."
        // 4096 bytes: a brace and padding only, so the trimmed text is "{".
        let braceAndSpaces = Data(("{" + String(repeating: " ", count: 4095)).utf8)
        XCTAssertEqual(braceAndSpaces.count, 4096)
        XCTAssertEqual(ZBError.message(from: braceAndSpaces, statusCode: 200), tooLong)
        // A key cut short with padding after it: 6 bytes and 4090 of padding.
        let cutKey = Data(("{\"a\":\"" + String(repeating: "\n", count: 4090)).utf8)
        XCTAssertEqual(cutKey.count, 4096)
        XCTAssertEqual(ZBError.message(from: cutKey, statusCode: 200), tooLong)
        // The same bytes one short of the window, with a short trimmed text,
        // are shown as they are.
        let short = Data(("{" + String(repeating: " ", count: 4094)).utf8)
        XCTAssertEqual(ZBError.message(from: short, statusCode: 200), "{")
        XCTAssertEqual(ZBError.message(from: Data("{oops".utf8), statusCode: 200), "{oops")
        // An array start fills a bigger window.
        let arraySpaces = Data(("[" + String(repeating: " ", count: 4095)).utf8)
        XCTAssertEqual(ZBError.message(from: arraySpaces, statusCode: 200), "[")
        let arrayWindow = Data(("[" + String(repeating: " ", count: (1 << 20) - 1)).utf8)
        XCTAssertEqual(ZBError.message(from: arrayWindow, statusCode: 200), tooLong)
        // A parseable object is read, whatever its size.
        let padded = Data((#"{"message":"m-text"}"# + String(repeating: " ", count: 5000)).utf8)
        XCTAssertEqual(ZBError.message(from: padded, statusCode: 200), "m-text")
    }

    /// The temporary file does not carry the target's name, so a last
    /// component at the 255-byte limit is written, and nothing is left beside it.
    func testADownloadToA255ByteNameIsWritten() throws {
        let dir = try scratchDirectory()
        defer { try? FileManager.default.removeItem(atPath: dir) }
        let name = String(repeating: "n", count: 251) + ".csv"
        XCTAssertEqual(name.utf8.count, 255)
        let target = URL(fileURLWithPath: dir).appendingPathComponent(name)
        try ZBFileManager.replaceFile(at: target, with: Data("one".utf8))
        try ZBFileManager.replaceFile(at: target, with: Data("two".utf8))
        XCTAssertEqual(try Data(contentsOf: target), Data("two".utf8))
        let source = URL(fileURLWithPath: dir).appendingPathComponent("source.tmp")
        try Data("three".utf8).write(to: source)
        try ZBFileManager.replaceFile(at: target, withContentsOf: source)
        XCTAssertEqual(try Data(contentsOf: target), Data("three".utf8))
        XCTAssertEqual(try FileManager.default.contentsOfDirectory(atPath: dir), [name])
    }

    /// A chain of links that does not end within 40 fails and leaves every
    /// link a link; a chain of 40 still reaches its file.
    func testASymlinkChainLongerThan40LinksFailsAndKeepsTheLinks() throws {
        let dir = try scratchDirectory()
        defer { try? FileManager.default.removeItem(atPath: dir) }
        let file = dir + "/file.csv"
        try Data("OLD".utf8).write(to: URL(fileURLWithPath: file))
        func chain(_ count: Int, _ label: String) throws -> [String] {
            var links: [String] = []
            var previous = "file.csv"
            for index in 1...count {
                let link = "\(dir)/\(label)-\(index)"
                try FileManager.default.createSymbolicLink(atPath: link, withDestinationPath: previous)
                previous = "\(label)-\(index)"
                links.append(link)
            }
            return links
        }
        let ok = try chain(40, "ok")
        try ZBFileManager.replaceFile(at: URL(fileURLWithPath: ok[39]), with: Data("NEW".utf8))
        XCTAssertEqual(try Data(contentsOf: URL(fileURLWithPath: file)), Data("NEW".utf8))
        for link in ok { XCTAssertNotNil(try? FileManager.default.destinationOfSymbolicLink(atPath: link), link) }

        let long = try chain(41, "long")
        XCTAssertThrowsError(try ZBFileManager.replaceFile(at: URL(fileURLWithPath: long[40]), with: Data("BAD".utf8)))
        let source = dir + "/source.tmp"
        try Data("BAD".utf8).write(to: URL(fileURLWithPath: source))
        XCTAssertThrowsError(try ZBFileManager.replaceFile(at: URL(fileURLWithPath: long[40]), withContentsOf: URL(fileURLWithPath: source)))
        XCTAssertEqual(try Data(contentsOf: URL(fileURLWithPath: file)), Data("NEW".utf8))
        for link in long { XCTAssertNotNil(try? FileManager.default.destinationOfSymbolicLink(atPath: link), link) }
        // A loop fails the same way.
        let loop = dir + "/loop"
        try FileManager.default.createSymbolicLink(atPath: loop, withDestinationPath: "loop")
        XCTAssertThrowsError(try ZBFileManager.replaceFile(at: URL(fileURLWithPath: loop), with: Data("BAD".utf8)))
        XCTAssertNotNil(try? FileManager.default.destinationOfSymbolicLink(atPath: loop))
        XCTAssertEqual(try FileManager.default.contentsOfDirectory(atPath: dir).filter { $0.hasSuffix(".zbtmp") }, [])
    }
}

extension TransportSafetyTests {
    /// Audit 2: a form field name with a double quote is refused (the name is
    /// quoted in the part header); a form value may hold one.
    func testAFormFieldNameWithADoubleQuoteIsRefused() throws {
        XCTAssertThrowsError(try ZBMultiPartRequest.validate(parameters: ["a\"b": "x"], filePathKey: "file", fileNames: ["a.csv"]))
        XCTAssertNoThrow(try ZBMultiPartRequest.validate(parameters: ["ab": "x\"y"], filePathKey: "file", fileNames: ["a.csv"]))
    }

    /// Audit 2: HTML is a whole tag in a body that does not start with { or [.
    func testTheHtmlRuleNeedsAWholeTagAndNeverAppliesToJson() {
        func html(_ text: String) -> Bool { ZBError.looksLikeHtml(Data(text.utf8)) }
        XCTAssertTrue(html("<!DOCTYPE html><p>"))
        XCTAssertTrue(html("\u{FEFF}  <HTML lang=en>"))
        XCTAssertTrue(html("<html"))
        XCTAssertTrue(html("<head/>"))
        XCTAssertTrue(html("text then <body>"))
        XCTAssertFalse(html("<header>x</header>"))
        XCTAssertFalse(html("<htmlx>"))
        XCTAssertFalse(html("{\"Credits\":\"7\",\"note\":\"<html>\"}"))
        XCTAssertFalse(html("  [\"<body>\"]"))
        XCTAssertFalse(html("a,b\n<html> newsletter,x\n".replacingOccurrences(of: "<html>", with: "<hml>")))
        XCTAssertTrue(html("a,b\n<html> newsletter,x\n"))
        let text = ZBError.message(from: Data("{\"note\":\"<html>\"}".utf8), statusCode: 200)
        XCTAssertFalse(text.contains("HTML error page"), text)
        let page = ZBError.message(from: Data("<html><title>Blocked</title></html>".utf8), statusCode: 403)
        XCTAssertTrue(page.contains("HTML error page"), page)
        let failure = ZBError.downloadFailure(Data("<html>".utf8), response: nil, statusCode: 200)
        XCTAssertNotNil(failure)
    }

    /// Audit 2: an unknown or differently cased validate status decodes.
    func testAnUnknownOrUpperCaseValidateStatusDecodes() throws {
        struct Box: Decodable { let status: ZBValidateStatus }
        func decode(_ raw: String) throws -> ZBValidateStatus {
            try JSONDecoder().decode(Box.self, from: Data("{\"status\":\"\(raw)\"}".utf8)).status
        }
        XCTAssertEqual(try decode("Valid"), .valid)
        XCTAssertEqual(try decode("CATCH-ALL"), .catchAll)
        XCTAssertEqual(try decode("brand-new"), .unknown)
        XCTAssertEqual(try decode(""), .none)
    }
}
