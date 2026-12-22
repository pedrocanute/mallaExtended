//
//  CalendarAuthorizationStatus.swift
//  Malla
//
//  Created by Pedro Canute on 21/12/26.
//

/// Represents the current calendar authorization status of the application.
///
/// Allows use cases to evaluate calendar permissions independently
/// of EventKit and determine the appropriate synchronization behavior.
nonisolated enum CalendarAuthorizationStatus: Equatable, Sendable {

    /// The user has not yet responded to a calendar access request.
    case notDetermined

    /// The application can create, retrieve, update, and delete events.
    case fullAccess

    /// The application can create events but cannot retrieve existing ones.
    case writeOnly

    /// The user has explicitly denied calendar access.
    case denied

    /// Calendar access is restricted by the system and cannot
    /// be changed directly by the user.
    case restricted
}
