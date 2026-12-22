//
//  CalendarEventInput.swift
//  Malla
//
//  Created by Pedro Canute on 21/12/26.
//

import Foundation

/// Represents the information required to create or update a calendar event.
///
/// Transfers event data between use cases and calendar service
/// implementations while keeping calendar operations independent
/// of the ``Trip`` entity and EventKit.
///
/// Each instance represents an immutable snapshot of the event information.
nonisolated struct CalendarEventInput: Equatable, Sendable {
    
    let title: String
    let location: String
    let startDate: Date
    let endDate: Date

    /// Indicates whether the event spans entire calendar days.
    /// Trip synchronization uses all-day events.
    let isAllDay: Bool
}
