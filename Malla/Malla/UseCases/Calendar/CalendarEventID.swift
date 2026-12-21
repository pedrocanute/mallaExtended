//
//  CalendarEventID.swift
//  Malla
//
//  Created by Pedro Canute on 21/12/26.
//

/// Represents the identifier of an event stored in an external calendar.
///
/// Provides type safety when referencing calendar events and prevents
/// unrelated string values from being used as event identifiers.
///
/// Used to maintain the association between a trip and its calendar event
/// during subsequent synchronization operations.
nonisolated struct CalendarEventID: Hashable, Sendable {
    let rawValue: String
}
