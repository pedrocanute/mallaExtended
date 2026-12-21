//
//  CalendarServiceError.swift
//  Malla
//
//  Created by Pedro Canute on 21/12/26.
//


/// Represents the errors that may occur during calendar operations.
///
/// Provides a consistent error model across calendar service
/// implementations without exposing framework-specific errors.
nonisolated enum CalendarServiceError: Error, Equatable, Sendable {

    /// The application does not have the required calendar permissions.
    case permissionDenied

    /// The referenced calendar event could not be found.
    case eventNotFound

    /// The requested calendar operation could not be completed.
    case operationFailed
}
