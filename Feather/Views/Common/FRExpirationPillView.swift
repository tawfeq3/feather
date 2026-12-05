//
//  FRExpirationPillView.swift
//  Feather
//
//  Created by samara on 7.05.2025.
//

import SwiftUI

// MARK: - View
// Normal state = translucent glass capsule. Revoked / expiration states stay solid colored.
struct FRExpirationPillView: View {
	let title: String
	let revoked: Bool
	let expiration: Date.ExpirationInfo?
	
	private var _text: String {
		revoked ? String.localized("Revoked") : (expiration?.formatted ?? title)
	}
	
	var body: some View {
		let label = Text(_text)
			.lineLimit(0)
			.font(.system(.subheadline, design: .rounded).weight(.bold))
			.padding(.horizontal, 14)
			.padding(.vertical, 7)
		
		if revoked || expiration != nil {
			label
				.foregroundStyle(.white)
				.background(_solidBackground)
				.overlay(
					Capsule().stroke(Color.white.opacity(0.22), lineWidth: 0.7)
				)
				.clipShape(Capsule())
		} else {
			label
				.foregroundStyle(Color.accentColor)
				.plusGlassPill()
		}
	}
	
	@ViewBuilder
	private var _solidBackground: some View {
		if revoked {
			Color.red
		} else if let expiration {
			expiration.color.opacity(0.85)
		} else {
			Color.accentColor
		}
	}
}
