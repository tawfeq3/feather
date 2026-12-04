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
		@State private var _showTerms = false
	
		var body: some View {
			Section {
				VStack(spacing: 14) {
					_title()
					Text(verbatim: "متجر متخصص في برامج تغير الموقع")
						.font(.body)
						.foregroundStyle(.secondary)
						.multilineTextAlignment(.center)
						.frame(maxWidth: .infinity)
				
					Button() {
						UIApplication.open(site)
					} label: {
						_sheetButton("للتواصل والدعم", filled: true)
					}
					.frame(height: 45)
					
					Button() {
						_showTerms = true
					} label: {
						_sheetButton("الشروط والأحكام", filled: false)
					}
					.frame(height: 45)
				}
				.padding(.vertical, 12)
				.buttonStyle(.plain)
				.plusFormRow()
			}
			.sheet(isPresented: $_showTerms) {
				PlusTermsView()
			}
		}
	
		@ViewBuilder
		private func _title() -> some View {
			VStack(alignment: .center, spacing: 12) {
				Image(systemName: "bag.fill")
					.font(.system(size: 38, weight: .bold))
					.foregroundStyle(.tint)
			
				Text(verbatim: "Plus Store")
					.font(.title)
					.bold()
			}
			.frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
		}
	
		@ViewBuilder
		private func _sheetButton(_ title: String, filled: Bool) -> some View {
			if filled {
				Text(title)
					.frame(maxWidth: .infinity, maxHeight: .infinity)
					.background(PlusAccentFill())
					.foregroundColor(.white)
					.clipShape(
						RoundedRectangle(cornerRadius: 12, style: .continuous)
					)
					.bold()
			} else {
				Text(title)
					.frame(maxWidth: .infinity, maxHeight: .infinity)
					.background(Color.accentColor.opacity(0.12))
					.foregroundColor(.accentColor)
					.clipShape(
						RoundedRectangle(cornerRadius: 12, style: .continuous)
					)
					.overlay(
						RoundedRectangle(cornerRadius: 12, style: .continuous)
							.stroke(Color.accentColor.opacity(0.35), lineWidth: 1)
					)
					.bold()
			}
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
