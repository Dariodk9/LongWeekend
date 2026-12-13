//
//  PageHeader.swift
//  LongWeekend
//
//  Created by Toni Torbarac on 13.12.2026..
//

import SwiftUI

struct PageHeader: View {
    let title: String
    let subtitle: String
    let icon: String

    var body: some View {
        HStack(alignment: .center, spacing: 16) {
            VStack(alignment: .leading, spacing: 6) {
                Text("LONGWEEKEND")
                    .font(.caption.bold())
                    .tracking(2)
                    .foregroundStyle(AppTheme.sand)

                Text(title)
                    .font(.title2.bold())
                    .foregroundStyle(.white)

                Text(subtitle)
                    .font(.subheadline)
                    .foregroundStyle(.white.opacity(0.85))
            }

            Spacer()

            Image(systemName: icon)
                .font(.system(size: 32))
                .foregroundStyle(AppTheme.sand)
                .accessibilityHidden(true)
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background {
            RoundedRectangle(
                cornerRadius: AppTheme.cornerRadius
            )
            .fill(AppTheme.primary.gradient)
        }
    }
}
