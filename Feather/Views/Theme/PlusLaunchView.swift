//
//  PlusLaunchView.swift
//  Feather
//
//  PlusStore brand mark + animated launch screen (ported from SayoSign's launch experience).
//  Drawn in SwiftUI after the app is already running; it only covers the first frames.
//

import SwiftUI

// MARK: - Brand mark
struct PlusBrandMark: View {
	var size: CGFloat = 104
	
	var body: some View {
		Group {
			if let image = PlusLogo.image {
				Image(uiImage: image)
					.resizable()
					.scaledToFill()
			} else {
				ZStack {
					LinearGradient(
						colors: [Color(red: 0.04, green: 0.09, blue: 0.18), Color(red: 0.02, green: 0.04, blue: 0.09)],
						startPoint: .top,
						endPoint: .bottom
					)
					Image(systemName: "location.fill")
						.font(.system(size: size * 0.42, weight: .bold))
						.foregroundStyle(Color.accentColor)
				}
			}
		}
		.frame(width: size, height: size)
		.clipShape(RoundedRectangle(cornerRadius: size * 0.225, style: .continuous))
		.overlay(
			RoundedRectangle(cornerRadius: size * 0.225, style: .continuous)
				.stroke(Color.white.opacity(0.14), lineWidth: 0.8)
		)
	}
}

// MARK: - Launch view
struct PlusLaunchView: View {
	@Environment(\.accessibilityReduceMotion) private var reduceMotion
	@State private var appeared = false
	@State private var glow = false
	@State private var shimmer = false
	
	// Fixed brand colors so the splash looks the same before the user's tint is applied.
	private let _blue = Color(red: 20 / 255, green: 110 / 255, blue: 235 / 255)
	private let _cyan = Color(red: 0, green: 150 / 255, blue: 200 / 255)
	
	var body: some View {
		ZStack {
			PlusBackground()
			
			// Soft halo behind the mark.
			Circle()
				.fill(
					RadialGradient(
						colors: [_blue.opacity(0.34), _cyan.opacity(0.09), Color.clear],
						center: .center,
						startRadius: 2,
						endRadius: 190
					)
				)
				.frame(width: 380, height: 380)
				.scaleEffect(glow ? 1.08 : 0.86)
				.opacity(glow ? 0.95 : 0.55)
				.blur(radius: 10)
			
			// Hairline ring that slowly turns.
			Circle()
				.trim(from: 0.03, to: 0.72)
				.stroke(
					AngularGradient(
						colors: [_blue.opacity(0), _blue.opacity(0.55), _cyan.opacity(0.12), _blue.opacity(0)],
						center: .center
					),
					style: StrokeStyle(lineWidth: 1.2, lineCap: .round)
				)
				.frame(width: 226, height: 226)
				.rotationEffect(.degrees(glow ? 360 : 0))
				.opacity(appeared ? 0.8 : 0)
			
			VStack(spacing: 22) {
				ZStack {
					PlusBrandMark(size: 104)
						.shadow(color: _blue.opacity(0.42), radius: 30, y: 14)
					// Thin light sweep across the mark.
					LinearGradient(
						colors: [Color.clear, Color.white.opacity(0.65), Color.clear],
						startPoint: .topLeading,
						endPoint: .bottomTrailing
					)
					.frame(width: 46, height: 150)
					.rotationEffect(.degrees(24))
					.offset(x: shimmer ? 120 : -120)
					.mask(
						RoundedRectangle(cornerRadius: 23, style: .continuous)
							.frame(width: 104, height: 104)
					)
					.allowsHitTesting(false)
				}
				.scaleEffect(appeared ? 1 : 0.72)
				.opacity(appeared ? 1 : 0)
				
				VStack(spacing: 8) {
					Text(verbatim: "PlusStore")
						.font(.system(size: 42, weight: .bold, design: .rounded))
						.tracking(-1)
						.foregroundStyle(
							LinearGradient(
								colors: [_blue, _cyan],
								startPoint: .leading,
								endPoint: .trailing
							)
						)
					Text(verbatim: "متخصص في برامج تغير الموقع")
						.font(.system(.subheadline, design: .rounded).weight(.medium))
						.foregroundStyle(.secondary)
				}
				.offset(y: appeared ? 0 : 10)
				.opacity(appeared ? 1 : 0)
				
				HStack(spacing: 5) {
					ForEach(0..<3, id: \.self) { i in
						Circle()
							.fill(_blue.opacity(0.7))
							.frame(width: 4.5, height: 4.5)
							.scaleEffect(glow ? 1 : 0.55)
							.opacity(glow ? 1 : 0.35)
							.animation(
								reduceMotion ? nil : .easeInOut(duration: 0.8).repeatForever(autoreverses: true).delay(Double(i) * 0.14),
								value: glow
							)
					}
				}
				.padding(.top, 2)
				.opacity(appeared ? 1 : 0)
			}
		}
		.ignoresSafeArea()
		.onAppear {
			guard !reduceMotion else {
				appeared = true
				return
			}
			withAnimation(.spring(response: 0.8, dampingFraction: 0.76)) { appeared = true }
			withAnimation(.easeInOut(duration: 3.4).repeatForever(autoreverses: true)) { glow = true }
			withAnimation(.easeInOut(duration: 1.6).repeatForever(autoreverses: false).delay(0.3)) { shimmer = true }
		}
		.accessibilityElement(children: .combine)
		.accessibilityLabel(Text(verbatim: "PlusStore. متخصص في برامج تغير الموقع"))
	}
}
