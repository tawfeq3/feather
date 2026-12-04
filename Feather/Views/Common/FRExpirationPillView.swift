//
//  FRExpirationPillView.swift
//  Feather
//
//  Created by samara on 7.05.2025.
//

import SwiftUI

// MARK: - View
// Restyled: glossy tint capsule with white text (revoked = red, expiration = status color).
struct FRExpirationPillView: View {
	let title: String
	let revoked: Bool
	let expiration: Date.ExpirationInfo?
	
	var body: some View {
		let textLabel = revoked
			? .localized("Revoked")
			: expiration?.formatted ?? title
		
		Text(textLabel)
			.lineLimit(0)
			.font(.system(.subheadline, design: .rounded).weight(.bold))
			.foregroundStyle(.white)
			.padding(.horizontal, 14)
			.padding(.vertical, 7)
			.background(_background)
			.overlay(
				Capsule().stroke(Color.white.opacity(0.22), lineWidth: 0.7)
			)
			.clipShape(Capsule())
	}
	
	@ViewBuilder
	private var _background: some View {
		if revoked {
			Color.red
		} else if let expiration {
			expiration.color.opacity(0.85)
		} else {
			PlusAccentFill()
		}
	}
}
