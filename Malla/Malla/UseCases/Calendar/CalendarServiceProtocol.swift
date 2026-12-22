//
//  CalendarServiceProtocol.swift
//  Malla
//
//  Created by Pedro Canute on 21/12/26.
//

/// Defines the operations required to synchronize trips with a calendar.
///
/// Provides an abstraction for calendar authorization and event management,
/// keeping the application independent of EventKit.
///
/// Implementations must translate framework-specific errors into
/// ``CalendarServiceError``.
///
/// ## Synchronization Rules
///
/// ### Event Duration
/// Trips are represented as all-day events covering the entire trip
/// period, including both departure and return dates.
///
/// ### Enabling Synchronization
/// Calendar authorization must be requested only when necessary.
/// Events must be created after the trip has been successfully saved.
///
/// ### Updating Trips
/// Changes to a synchronized trip must update the existing event
/// using its stored ``CalendarEventID``.
///
/// ### Disabling Synchronization
/// Disabling synchronization and saving the trip must remove the
/// linked calendar event. The stored identifier must be cleared
/// after successful removal.
///
/// Cancelling the editing process must leave the calendar unchanged.
///
/// ### Deleting Trips
/// Deleting a synchronized trip must also trigger the removal
/// of its associated calendar event.
///
/// ### Missing Events
/// If a linked event cannot be found, the service must throw
/// ``CalendarServiceError/eventNotFound``.
///
/// The application must inform the user and avoid automatically
/// creating a replacement event to prevent duplicates.
///
/// ### Synchronization Failures
/// Calendar operations must remain independent of trip persistence.
///
/// - Important: A synchronization failure must never invalidate
///   a previously saved trip or its checklist.
nonisolated protocol CalendarServiceProtocol: Sendable {
    
    /// Retrieves the current calendar authorization status without
    /// requesting additional permissions.
    ///
    /// - Returns: The current ``CalendarAuthorizationStatus``.
    func authorizationStatus() async -> CalendarAuthorizationStatus

    /// Requests full calendar access to manage trip events.
    ///
    /// - Returns: The authorization status after the request.
    /// - Throws: ``CalendarServiceError`` if the request cannot be completed.
    ///
    /// - Note: A denied permission is represented by the returned
    ///   authorization status.
    func requestFullAccess() async throws(CalendarServiceError) -> CalendarAuthorizationStatus
    
    /// Creates a calendar event using the provided trip information.
    ///
    /// - Parameter input: The information required to create the event.
    /// - Returns: The identifier of the newly created event.
    /// - Throws: ``CalendarServiceError`` if permission is denied
    ///   or the creation fails.
    func createEvent(_ input: CalendarEventInput) async throws(CalendarServiceError) -> CalendarEventID
    
    /// Retrieves an existing calendar event using its identifier.
    ///
    /// - Parameter id: The identifier of the event to retrieve.
    /// - Returns: The information associated with the requested event.
    /// - Throws: ``CalendarServiceError`` if permission is denied,
    ///   the event cannot be found, or the operation fails.
    func fetchEvent(_ id: CalendarEventID) async throws(CalendarServiceError) -> CalendarEventInput

    /// Updates an existing calendar event with new information.
    ///
    /// - Parameters:
    ///   - id: The identifier of the event to update.
    ///   - input: The updated event information.
    /// - Throws: ``CalendarServiceError`` if permission is denied,
    ///   the event cannot be found, or the operation fails.
    ///
    /// - Important: If the original event cannot be found, the service
    ///   must throw ``CalendarServiceError/eventNotFound`` without
    ///   automatically creating a replacement event to prevent duplicates.
    func updateEvent(_ id: CalendarEventID, with input: CalendarEventInput) async throws(CalendarServiceError)

    /// Removes an existing event from the calendar.
    ///
    /// - Parameter id: The identifier of the event to delete.
    /// - Throws: ``CalendarServiceError`` if permission is denied,
    ///   the event cannot be found, or the operation fails.
    func deleteEvent(_ id: CalendarEventID) async throws(CalendarServiceError)
}
