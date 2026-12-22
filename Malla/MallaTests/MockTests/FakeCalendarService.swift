//
//  FakeCalendarService.swift
//  Malla
//
//  Created by Pedro Canute on 21/12/26.
//

import Foundation
@testable import Malla

/// An in-memory calendar service used to simulate calendar
/// operations and authorization scenarios during unit tests.
actor FakeCalendarService: CalendarServiceProtocol {

    private var events: [CalendarEventID: CalendarEventInput] = [:]

    private var status: CalendarAuthorizationStatus = .notDetermined

    private var shouldGrantAccess = true

    private var shouldFail = false
    
    func authorizationStatus() async -> CalendarAuthorizationStatus {
        return status
    }
    
    func requestFullAccess() async throws(CalendarServiceError) -> CalendarAuthorizationStatus {
        if status == .fullAccess || status == .denied || status == .restricted {
            return status
        }
        guard !shouldFail else {
            throw CalendarServiceError.operationFailed
        }
        
        status = shouldGrantAccess ? .fullAccess : .denied
        return status
    }
    
    func createEvent(_ input: CalendarEventInput) async throws(CalendarServiceError) -> CalendarEventID {
        
        try verifyStatus()
        
        let id = CalendarEventID(rawValue: UUID().uuidString)
        events[id] = input
        return id
    }
    
    func fetchEvent(_ id: CalendarEventID) async throws(CalendarServiceError) -> CalendarEventInput {
        
       try  verifyStatus()
        
        guard let event = events[id] else {
            throw CalendarServiceError.eventNotFound
        }
        
        return event
    }
    
    func updateEvent(_ id: CalendarEventID, with input: CalendarEventInput) async throws(CalendarServiceError) {
        
        try verifyStatus()
        
        guard events[id] != nil else {
            throw CalendarServiceError.eventNotFound
        }
        
        events[id] = input
    }
    
    func deleteEvent(_ id: CalendarEventID) async throws(CalendarServiceError) {
        
        try verifyStatus()
        
        guard events.removeValue(forKey: id) != nil else {
            throw CalendarServiceError.eventNotFound
        }
    }
    
    func verifyStatus() throws(CalendarServiceError) {
        guard status == .fullAccess else {
            throw CalendarServiceError.permissionDenied
        }
        
        guard !shouldFail else {
            throw CalendarServiceError.operationFailed
        }
    }
    
    func setShouldGrantAccess(_ value: Bool) {
        shouldGrantAccess = value
    }

    func setShouldFail(_ value: Bool) {
        shouldFail = value
    }
}
