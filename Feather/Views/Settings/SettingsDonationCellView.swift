//
//  SettingsDonationCellView.swift
//  Feather
//
//  Created by samara on 30.04.2025.
//

#if !NIGHTLY && !DEBUG
	import SwiftUI
	import NimbleViews

	struct SettingsDonationCellView: View {
		var site: String
	
		var body: some View {
			Section {
				VStack(spacing: 14) {
					_title()
					Text(verbatim: "متخصص في برامج تغيير الموقع")
						.font(.body)
						.foregroundStyle(.secondary)
						.multilineTextAlignment(.center)
						.frame(maxWidth: .infinity)
					_credits()
				}
				.padding(.vertical, 12)
				.buttonStyle(.plain)
				.plusFormRow()
			}
		}
	
		@ViewBuilder
		private func _title() -> some View {
			VStack(alignment: .center, spacing: 12) {
				PlusBrandMark(size: 76)
					.shadow(color: Color.accentColor.opacity(0.30), radius: 14, y: 6)
			
				Text(verbatim: "Plus GPS")
					.font(.title)
					.bold()
			}
			.frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
		}
	
		// Developer credit: gradient name inside a soft glass capsule.
		@ViewBuilder
		private func _credits() -> some View {
			VStack(spacing: 6) {
				Text(verbatim: "developed by")
					.font(.system(.caption, design: .rounded).weight(.medium))
					.foregroundStyle(.secondary)
					.textCase(.uppercase)
					.tracking(1.2)
				
				HStack(spacing: 8) {
					Image(systemName: "chevron.left.forwardslash.chevron.right")
						.font(.system(size: 13, weight: .bold))
					Text(verbatim: "Tawfiq AlMutairi")
						.font(.system(.headline, design: .rounded).weight(.bold))
				}
				.foregroundStyle(
					LinearGradient(
						colors: [Color.accentColor, PlusTheme.cyan],
						startPoint: .leading,
						endPoint: .trailing
					)
				)
				.padding(.horizontal, 18)
				.padding(.vertical, 10)
				.plusGlassPill()
			}
			.frame(maxWidth: .infinity)
			.padding(.top, 4)
		}
	
		// Same glass look for both buttons (like the Download / Sign buttons).
		private func _sheetButton(_ title: String) -> some View {
			Text(title)
				.font(.system(.body, design: .rounded).weight(.bold))
				.foregroundStyle(Color.accentColor)
				.frame(maxWidth: .infinity, maxHeight: .infinity)
				.plusGlassPill()
		}
	}

	// MARK: - Terms & Conditions
	struct PlusTermsView: View {
		@Environment(\.dismiss) private var dismiss
		
		private let _terms: [(symbol: String, text: String)] = [
			("calendar", "الاشتراك لمدة سنة لجهاز واحد فقط ولا يمكن نقل الاشتراك لجهاز آخر."),
			("arrow.triangle.2.circlepath", "الدعم والتحديث لتطبيق مستمر طول فترة الاشتراك"),
			("xmark.circle.fill", "لا يمكنك إلغاء الاشتراك بعد الدفع."),
			("exclamationmark.triangle.fill", "عند إغلاق ابل للشهادة لايوجد اي تعويض نهائياً. لأن ابل مالها امان بشهادات."),
			("iphone", "جميع التطبيقات قابلة للتثبيت على أجهزة iPhone وiPad وiPod فقط."),
			("info.circle.fill", "ملاحظة: المتجر لا يدعم الجلبريك أو مخلفات الجلبريك. تأكد أن جهازك نظيف قبل الاشتراك.")
		]
		
		var body: some View {
			NavigationView {
				ScrollView {
					VStack(spacing: 12) {
						ForEach(_terms.indices, id: \.self) { index in
							HStack(alignment: .top, spacing: 14) {
								PlusIconBadge(symbol: _terms[index].symbol)
								Text(verbatim: _terms[index].text)
									.font(.body)
									.multilineTextAlignment(.leading)
									.frame(maxWidth: .infinity, alignment: .leading)
									.fixedSize(horizontal: false, vertical: true)
							}
							.padding(16)
							.background(PlusCardFill(radius: PlusTheme.Radius.row))
						}
					}
					.padding(16)
				}
				.background(PlusBackground())
				.navigationTitle(Text(verbatim: "الشروط والأحكام"))
				.navigationBarTitleDisplayMode(.inline)
				.toolbar {
					ToolbarItem(placement: .navigationBarLeading) {
						Button {
							dismiss()
						} label: {
							Image(systemName: "xmark.circle.fill")
								.symbolRenderingMode(.hierarchical)
								.foregroundStyle(.secondary)
						}
					}
				}
			}
		}
	}

#endif
