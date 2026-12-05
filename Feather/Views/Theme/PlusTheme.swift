//
//  PlusTheme.swift
//  Feather
//
//  Visual layer only (colors, backgrounds, cards, buttons). Ported from the SayoSign
//  "Ink & Ribbon" design in the blue Plus palette. Nothing here touches signing,
//  installation, storage or networking.
//

import SwiftUI
import UIKit

// MARK: - Defaults
/// Default tint = Plus blue. `register` never overrides a color the user already picked.
enum PlusDefaults {
	static let tintHex = "#146EEB"
	static let registered: Bool = {
		UserDefaults.standard.register(defaults: ["Feather.userTintColor": tintHex])
		return true
	}()
}

// MARK: - Tokens
enum PlusTheme {
	static func adaptive(light: UIColor, dark: UIColor) -> Color {
		Color(uiColor: UIColor { traits in
			traits.userInterfaceStyle == .dark ? dark : light
		})
	}
	
	static func rgb(_ r: CGFloat, _ g: CGFloat, _ b: CGFloat) -> UIColor {
		UIColor(red: r / 255, green: g / 255, blue: b / 255, alpha: 1)
	}
	
	static let background = adaptive(light: rgb(238, 245, 252), dark: rgb(5, 9, 16))
	static let surface = adaptive(
		light: UIColor(red: 0.98, green: 0.99, blue: 1.0, alpha: 0.72),
		dark: UIColor(red: 0.05, green: 0.10, blue: 0.17, alpha: 0.60)
	)
	static let border = adaptive(light: rgb(208, 222, 237), dark: rgb(30, 52, 74))
	static let shadow = adaptive(
		light: UIColor(red: 0.05, green: 0.15, blue: 0.30, alpha: 0.12),
		dark: UIColor(red: 0, green: 0, blue: 0, alpha: 0.44)
	)
	static let cyan = adaptive(light: rgb(0, 150, 200), dark: rgb(80, 205, 235))
	static let mint = adaptive(light: rgb(39, 145, 153), dark: rgb(111, 230, 222))
	static let gold = adaptive(light: rgb(176, 129, 39), dark: rgb(241, 196, 111))
	static let indigo = adaptive(light: rgb(60, 100, 210), dark: rgb(130, 170, 255))
	
	enum Radius {
		static let card: CGFloat = 22
		static let row: CGFloat = 20
		static let control: CGFloat = 14
	}
}

// MARK: - Backgrounds
struct PlusBackground: View {
	@Environment(\.colorScheme) private var scheme
	
	var body: some View {
		ZStack {
			PlusTheme.background
			RadialGradient(
				colors: [Color.accentColor.opacity(scheme == .dark ? 0.28 : 0.15), Color.clear],
				center: UnitPoint(x: 0.1, y: -0.05),
				startRadius: 10,
				endRadius: 520
			)
			RadialGradient(
				colors: [PlusTheme.cyan.opacity(scheme == .dark ? 0.20 : 0.09), Color.clear],
				center: UnitPoint(x: 0.95, y: 1.05),
				startRadius: 10,
				endRadius: 500
			)
		}
		.frame(maxWidth: .infinity, maxHeight: .infinity)
		.ignoresSafeArea()
	}
}

/// Glossy fill in the current tint (used by pills and buttons).
struct PlusAccentFill: View {
	var body: some View {
		ZStack {
			Color.accentColor
			LinearGradient(
				colors: [Color.white.opacity(0.22), Color.clear, Color.black.opacity(0.14)],
				startPoint: .top,
				endPoint: .bottom
			)
		}
	}
}

// MARK: - Cards
/// Rounded glass card used behind Library rows.
struct PlusCardFill: View {
	var radius: CGFloat = PlusTheme.Radius.card
	
	var body: some View {
		RoundedRectangle(cornerRadius: radius, style: .continuous)
			.fill(.ultraThinMaterial)
			.overlay(
				RoundedRectangle(cornerRadius: radius, style: .continuous)
					.fill(PlusTheme.surface)
			)
			.overlay(
				RoundedRectangle(cornerRadius: radius, style: .continuous)
					.stroke(
						LinearGradient(
							colors: [
								Color.white.opacity(0.18),
								PlusTheme.cyan.opacity(0.14),
								PlusTheme.border.opacity(0.35)
							],
							startPoint: .topLeading,
							endPoint: .bottomTrailing
						),
						lineWidth: 0.9
					)
			)
	}
}

/// Flat glass fill for rows inside grouped Forms (the Form already rounds the corners).
struct PlusRowFill: View {
	var body: some View {
		Rectangle()
			.fill(.ultraThinMaterial)
			.overlay(Rectangle().fill(PlusTheme.surface))
	}
}

// MARK: - Icon badge
struct PlusIconBadge: View {
	let symbol: String
	var tint: Color = .accentColor
	var size: CGFloat = 34
	
	var body: some View {
		ZStack {
			RoundedRectangle(cornerRadius: size * 0.32, style: .continuous)
				.fill(
					LinearGradient(
						colors: [tint.opacity(0.24), tint.opacity(0.08)],
						startPoint: .topLeading,
						endPoint: .bottomTrailing
					)
				)
			RoundedRectangle(cornerRadius: size * 0.32, style: .continuous)
				.stroke(
					LinearGradient(
						colors: [Color.white.opacity(0.42), tint.opacity(0.10)],
						startPoint: .topLeading,
						endPoint: .bottomTrailing
					),
					lineWidth: 0.8
				)
			Image(systemName: symbol)
				.font(.system(size: size * 0.44, weight: .semibold))
				.symbolRenderingMode(.hierarchical)
				.foregroundStyle(tint)
		}
		.frame(width: size, height: size)
		.accessibilityHidden(true)
	}
}

// MARK: - Empty state
struct PlusEmptyState: View {
	let title: String
	let subtitle: String
	var symbol: String = "shippingbox.fill"
	
	var body: some View {
		VStack(spacing: 14) {
			ZStack {
				Circle()
					.fill(Color.accentColor.opacity(0.08))
					.frame(width: 104, height: 104)
				Circle()
					.stroke(Color.accentColor.opacity(0.10), lineWidth: 1)
					.frame(width: 80, height: 80)
				Image(systemName: symbol)
					.font(.system(size: 32, weight: .medium))
					.foregroundStyle(Color.accentColor)
			}
			VStack(spacing: 6) {
				Text(verbatim: title)
					.font(.title3.weight(.semibold))
					.multilineTextAlignment(.center)
				Text(verbatim: subtitle)
					.font(.subheadline)
					.foregroundStyle(.secondary)
					.multilineTextAlignment(.center)
					.fixedSize(horizontal: false, vertical: true)
			}
		}
		.padding(.horizontal, 32)
		.frame(maxWidth: .infinity, maxHeight: .infinity)
	}
}

// MARK: - Glass pill (translucent capsule button)
struct PlusGlassPill: ViewModifier {
	func body(content: Content) -> some View {
		if #available(iOS 26.0, *) {
			content
				.glassEffect(.regular.tint(Color.accentColor.opacity(0.22)), in: Capsule())
		} else {
			content
				.background(Capsule().fill(.ultraThinMaterial))
				.background(Capsule().fill(Color.accentColor.opacity(0.10)))
				.overlay(Capsule().stroke(Color.accentColor.opacity(0.35), lineWidth: 0.8))
		}
	}
}

// MARK: - View helpers
extension View {
	/// Translucent glass capsule (Liquid Glass on iOS 26, material + hairline before).
	func plusGlassPill() -> some View {
		modifier(PlusGlassPill())
	}

	/// A Library row as a floating glass card (plain List).
	func plusListRow() -> some View {
		self
			.listRowSeparator(.hidden)
			.listRowInsets(EdgeInsets(top: 12, leading: 28, bottom: 12, trailing: 28))
			.listRowBackground(
				PlusCardFill(radius: PlusTheme.Radius.row)
					.padding(.horizontal, 14)
					.padding(.vertical, 4)
			)
	}
	
	/// A row inside a grouped Form with the glass fill.
	func plusFormRow() -> some View {
		self.listRowBackground(PlusRowFill())
	}
	
	/// Hides the default list/form background and puts the Plus background behind it.
	func plusScreenBackground() -> some View {
		self
			.scrollContentBackground(.hidden)
			.background(PlusBackground())
	}
	
	/// Rounded system font everywhere (iOS 16.1+), like SayoSign.
	@ViewBuilder
	func plusRootStyle() -> some View {
		if #available(iOS 16.1, *) {
			self.fontDesign(.rounded)
		} else {
			self
		}
	}
}
