//
//  FakeCalendarServiceTests.swift
//  Malla
//
//  Created by Pedro Canute on 21/12/26.
//

import Foundation
import Testing
@testable import Malla

@Suite("FakeCalendarService Tests")
struct FakeCalendarServiceTests {
    
    @Test("It should grant full calendar access")
    func grantsFullAccess() async throws {
        
        // Arrange
        let service = FakeCalendarService()
        
        // Act
        let status = try await service.requestFullAccess()
        
        // Assert
        #expect(status == .fullAccess)
    }
    
    @Test("It should deny calendar access")
    func deniesCalendarAccess() async throws {
        let service = FakeCalendarService()
        await service.setShouldGrantAccess(false)
        
        let status = try await service.requestFullAccess()
        
        #expect(status == .denied)
    }
    
    @Test("It should throw an error when authorization fails")
    func throwsWhenAuthorizationFails() async {
        let service = FakeCalendarService()
        await service.setShouldFail(true)
        
        await #expect(throws: CalendarServiceError.operationFailed) {
            try await service.requestFullAccess()
        }
    }
    
    // MARK: - Helpers
    
    private func makeEvent(_ city: String) -> CalendarEventInput {
        let start = Date(timeIntervalSince1970: 1_800_000_000)
        
        return CalendarEventInput(
            title: "Viagem para \(city)",
            location: city,
            startDate: start,
            endDate: start.addingTimeInterval(3600),
            isAllDay: false
        )
    }
    
    private func makeAuthorizedService() async throws -> FakeCalendarService {
        let service = FakeCalendarService()
        _ = try await service.requestFullAccess()
        return service
    }
    
    private func expectOperationsToFail(
        on service: FakeCalendarService,
        id: CalendarEventID,
        with error: CalendarServiceError
    ) async {
        let input = makeEvent("Recife")
        
        await #expect(throws: error) {
            try await service.createEvent(input)
        }
        
        await #expect(throws: error) {
            try await service.fetchEvent(id)
        }
        
        await #expect(throws: error) {
            try await service.updateEvent(id, with: input)
        }
        
        await #expect(throws: error) {
            try await service.deleteEvent(id)
        }
    }
    
    // MARK: - Authorization
    
    @Test("Checking authorization leaves the initial status unchanged")
    func startsWithUndeterminedAccess() async {
        
        // Arrange
        let service = FakeCalendarService()
        
        // Act and Assert
        #expect(await service.authorizationStatus() == .notDetermined)
        #expect(await service.authorizationStatus() == .notDetermined)
    }
    
    @Test(
        "A second request preserves the user's decision",
        arguments: [true, false]
    )
    func preservesAuthorization(granted: Bool) async throws {
        
        // Arrange
        let service = FakeCalendarService()
        let expected: CalendarAuthorizationStatus =
        granted ? .fullAccess : .denied
        
        await service.setShouldGrantAccess(granted)
        
        // Act
        let first = try await service.requestFullAccess()
        
        await service.setShouldGrantAccess(!granted)
        
        let second = try await service.requestFullAccess()
        
        // Assert
        #expect(first == expected)
        #expect(second == expected)
        #expect(await service.authorizationStatus() == expected)
    }
    
    @Test("Authorization can be retried after a technical failure")
    func retriesAfterFailure() async throws {
        
        // Arrange
        let service = FakeCalendarService()
        await service.setShouldFail(true)
        
        // Act and Assert
        await #expect(throws: CalendarServiceError.operationFailed) {
            try await service.requestFullAccess()
        }
        
        #expect(await service.authorizationStatus() == .notDetermined)
        
        await service.setShouldFail(false)
        
        let status = try await service.requestFullAccess()
        
        #expect(status == .fullAccess)
    }
    
    // MARK: - Events
    
    @Test("Creating two events returns distinct IDs and preserves both inputs")
    func createsAndFetchesEvents() async throws {
        
        // Arrange
        let service = try await makeAuthorizedService()
        let first = makeEvent("Salvador")
        let second = makeEvent("Curitiba")
        
        // Act
        let firstID = try await service.createEvent(first)
        let secondID = try await service.createEvent(second)
        
        // Assert
        #expect(firstID != secondID)
        #expect(try await service.fetchEvent(firstID) == first)
        #expect(try await service.fetchEvent(secondID) == second)
    }
    
    @Test("Fetching a missing event throws eventNotFound")
    func throwsWhenEventDoesNotExist() async throws {
        
        // Arrange
        let service = try await makeAuthorizedService()
        let id = CalendarEventID(rawValue: "missing")
        
        // Act and Assert
        await #expect(throws: CalendarServiceError.eventNotFound) {
            try await service.fetchEvent(id)
        }
    }
    
    @Test("Updating an event preserves its ID and leaves other events unchanged")
    func updatesOnlySelectedEvent() async throws {
        
        // Arrange
        let service = try await makeAuthorizedService()
        
        let id = try await service.createEvent(makeEvent("Salvador"))
        
        let other = makeEvent("Curitiba")
        let otherID = try await service.createEvent(other)
        
        let updated = makeEvent("Recife")
        
        // Act
        try await service.updateEvent(id, with: updated)
        
        // Assert
        #expect(try await service.fetchEvent(id) == updated)
        #expect(try await service.fetchEvent(otherID) == other)
    }
    
    @Test("Updating a deleted event fails and leaves its ID missing")
    func rejectsUpdateAfterDeletion() async throws {
        
        // Arrange
        let service = try await makeAuthorizedService()
        let id = try await service.createEvent(makeEvent("Salvador"))
        
        try await service.deleteEvent(id)
        
        let updated = makeEvent("Recife")
        
        // Act and Assert
        await #expect(throws: CalendarServiceError.eventNotFound) {
            try await service.updateEvent(id, with: updated)
        }
        
        await #expect(throws: CalendarServiceError.eventNotFound) {
            try await service.fetchEvent(id)
        }
    }
    
    @Test("Deleting an event removes only that event and fails on a second attempt")
    func deletesOnlySelectedEvent() async throws {
        
        // Arrange
        let service = try await makeAuthorizedService()
        
        let id = try await service.createEvent(makeEvent("Salvador"))
        
        let other = makeEvent("Curitiba")
        let otherID = try await service.createEvent(other)
        
        // Act
        try await service.deleteEvent(id)
        
        // Assert
        await #expect(throws: CalendarServiceError.eventNotFound) {
            try await service.fetchEvent(id)
        }
        
        await #expect(throws: CalendarServiceError.eventNotFound) {
            try await service.deleteEvent(id)
        }
        
        #expect(try await service.fetchEvent(otherID) == other)
    }
    
    // MARK: - Operation errors
    
    @Test(
        "Event operations require authorization",
        arguments: [false, true]
    )
    func rejectsUnauthorizedOperations(
        explicitlyDenied: Bool
    ) async throws {
        
        // Arrange
        let service = FakeCalendarService()
        
        if explicitlyDenied {
            await service.setShouldGrantAccess(false)
            _ = try await service.requestFullAccess()
        }
        
        // Act and Assert
        await expectOperationsToFail(
            on: service,
            id: CalendarEventID(rawValue: "missing"),
            with: .permissionDenied
        )
    }
    
    @Test("A technical failure leaves the saved event unchanged")
    func preservesEventAfterFailure() async throws {
        
        // Arrange
        let service = try await makeAuthorizedService()
        let original = makeEvent("Salvador")
        
        let id = try await service.createEvent(original)
        
        // Act
        await service.setShouldFail(true)
        
        await expectOperationsToFail(
            on: service,
            id: id,
            with: .operationFailed
        )
        
        await service.setShouldFail(false)
        
        // Assert
        #expect(try await service.fetchEvent(id) == original)
    }
    
    @Test("A one-day trip keeps the same first and last day")
    func preservesSingleDayTrip() async throws {

        // Arrange
        let service = try await makeAuthorizedService()
        let day = Date(timeIntervalSince1970: 1_800_057_600)

        let input = CalendarEventInput(
            title: "Viagem para Recife",
            location: "Recife",
            startDate: day,
            endDate: day,
            isAllDay: true
        )

        // Act
        let id = try await service.createEvent(input)
        let saved = try await service.fetchEvent(id)

        // Assert
        #expect(saved == input)
    }
}
