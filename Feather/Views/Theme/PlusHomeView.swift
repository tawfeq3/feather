//
//  PlusHomeView.swift
//  Feather
//
//  "الرئيسية" tab: greeting (Saudi time), certificate card, quick actions, recent activity.
//  Ported from the SayoSign home. UI only: it reads the same Core Data / certificate
//  data Feather already uses and sends the same import actions to the Library.
//

import SwiftUI
import CoreData
import NimbleViews

// MARK: - Tabs & routing
enum PlusTab: Int {
	case home = 0
	case apps = 1
	case library = 2
}

/// Lets the Home tab ask the Library tab to open its existing import flows.
final class PlusRouter: ObservableObject {
	static let shared = PlusRouter()
	enum Action: Equatable {
		case importIPA
		case importURL
	}
	@Published var pending: Action?
	private init() {}
}

// MARK: - Brand badge (logo + name), shown on every tab
struct PlusBrandBadge: View {
	var size: CGFloat = 26
	var large = false
	
	var body: some View {
		HStack(spacing: large ? 10 : 7) {
			PlusBrandMark(size: size)
			Text(verbatim: "PlusStore")
				.font(.system(large ? .title3 : .headline, design: .rounded).weight(.bold))
				.lineLimit(1)
				.fixedSize(horizontal: true, vertical: true)
				.foregroundStyle(
					LinearGradient(
						colors: [Color.accentColor, PlusTheme.cyan],
						startPoint: .leading,
						endPoint: .trailing
					)
				)
		}
		.fixedSize(horizontal: true, vertical: false)
		.accessibilityElement(children: .combine)
	}
}

// MARK: - Circle icon button (same look on every tab)
struct PlusCircleIcon: View {
	let symbol: String
	
	var body: some View {
		Image(systemName: symbol)
			.font(.system(size: 16, weight: .bold))
			.foregroundStyle(.primary)
			.frame(width: 40, height: 40)
			.background(
				Circle()
					.fill(.ultraThinMaterial)
					.overlay(Circle().stroke(PlusTheme.border.opacity(0.7), lineWidth: 0.7))
			)
	}
}

// MARK: - Toolbar: remove the automatic Liquid Glass bubble (iOS 26)
extension ToolbarContent {
	/// Keeps a toolbar item flat, so it looks exactly like the Home tab's top bar.
	@ToolbarContentBuilder
	func plusFlatToolbar() -> some ToolbarContent {
		if #available(iOS 26.0, *) {
			self.sharedBackgroundVisibility(.hidden)
		} else {
			self
		}
	}
}

// MARK: - Press style
struct PlusPressStyle: ButtonStyle {
	func makeBody(configuration: Configuration) -> some View {
		configuration.label
			.scaleEffect(configuration.isPressed ? 0.97 : 1)
			.opacity(configuration.isPressed ? 0.92 : 1)
			.animation(.easeOut(duration: 0.15), value: configuration.isPressed)
	}
}

// MARK: - Quick action tile
struct PlusQuickTile: View {
	let title: String
	let subtitle: String
	let symbol: String
	var tint: Color = .accentColor
	let action: () -> Void
	
	var body: some View {
		Button {
			UIImpactFeedbackGenerator(style: .light).impactOccurred()
			action()
		} label: {
			VStack(alignment: .leading, spacing: 10) {
				HStack(alignment: .top) {
					PlusIconBadge(symbol: symbol, tint: tint, size: 42)
					Spacer(minLength: 4)
					Image(systemName: "arrow.up.right")
						.font(.system(size: 9, weight: .bold))
						.foregroundStyle(.secondary)
						.flipsForRightToLeftLayoutDirection(true)
						.padding(7)
						.background(Circle().fill(Color.secondary.opacity(0.12)))
						.accessibilityHidden(true)
				}
				Spacer(minLength: 2)
				VStack(alignment: .leading, spacing: 2) {
					Text(verbatim: title)
						.font(.system(.subheadline, design: .rounded).weight(.semibold))
						.foregroundStyle(.primary)
						.lineLimit(2)
						.multilineTextAlignment(.leading)
					Text(verbatim: subtitle)
						.font(.system(size: 11, weight: .medium, design: .rounded))
						.foregroundStyle(.secondary)
						.lineLimit(2)
						.multilineTextAlignment(.leading)
				}
			}
			.frame(maxWidth: .infinity, minHeight: 118, alignment: .leading)
			.padding(13)
			.background(PlusCardFill(radius: 18))
		}
		.buttonStyle(PlusPressStyle())
	}
}

// MARK: - Home
struct PlusHomeView: View {
	var onNavigate: (PlusTab) -> Void
	
	init(onNavigate: @escaping (PlusTab) -> Void) {
		self.onNavigate = onNavigate
	}
	
	@State private var _now = Date()
	@State private var _decoded: Certificate?
	@State private var _isSettingsPresenting = false
	
	@AppStorage("feather.selectedCert") private var _storedSelectedCert: Int = 0
	
	@FetchRequest(
		entity: CertificatePair.entity(),
		sortDescriptors: [NSSortDescriptor(keyPath: \CertificatePair.date, ascending: false)],
		animation: .snappy
	) private var _certificates: FetchedResults<CertificatePair>
	
	@FetchRequest(
		entity: Signed.entity(),
		sortDescriptors: [NSSortDescriptor(keyPath: \Signed.date, ascending: false)],
		animation: .snappy
	) private var _signedApps: FetchedResults<Signed>
	
	@FetchRequest(
		entity: Imported.entity(),
		sortDescriptors: [NSSortDescriptor(keyPath: \Imported.date, ascending: false)],
		animation: .snappy
	) private var _importedApps: FetchedResults<Imported>
	
	private let _blue = Color(red: 20 / 255, green: 110 / 255, blue: 235 / 255)
	
	// MARK: Data
	private var _selectedCertificate: CertificatePair? {
		guard
			_storedSelectedCert >= 0,
			_storedSelectedCert < _certificates.count
		else {
			return nil
		}
		return _certificates[_storedSelectedCert]
	}
	
	private var _expirationDate: Date? {
		_selectedCertificate?.expiration ?? _decoded?.ExpirationDate
	}
	
	private var _daysLeft: Int {
		guard let expiration = _expirationDate else { return 0 }
		return max(0, Calendar.current.dateComponents([.day], from: _now, to: expiration).day ?? 0)
	}
	
	private var _isExpired: Bool {
		guard let expiration = _expirationDate else { return false }
		return expiration < _now
	}
	
	private var _isRevoked: Bool {
		_selectedCertificate?.revoked == true
	}
	
	private var _validity: CGFloat {
		guard let expiration = _expirationDate else { return 0.02 }
		let start = _decoded?.CreationDate ?? expiration.addingTimeInterval(-365 * 24 * 3600)
		let total = expiration.timeIntervalSince(start)
		guard total > 0 else { return 0.02 }
		return CGFloat(max(0.02, min(1, expiration.timeIntervalSince(_now) / total)))
	}
	
	private var _isWildcard: Bool {
		let appID = _decoded?.Entitlements?["application-identifier"]?.value as? String
		return appID?.hasSuffix("*") == true
	}
	
	private var _deviceLine: String? {
		_decoded?.ProvisionedDevices?.first ?? _decoded?.TeamName
	}
	
	/// Good morning / good evening by Saudi Arabia time (Asia/Riyadh).
	private var _greeting: String {
		var calendar = Calendar(identifier: .gregorian)
		calendar.timeZone = TimeZone(identifier: "Asia/Riyadh") ?? .current
		let hour = calendar.component(.hour, from: _now)
		return (1..<12).contains(hour) ? "صباح الخير" : "مساء الخير"
	}
	
	private var _expiryText: String {
		guard let expiration = _expirationDate else { return "" }
		let formatter = DateFormatter()
		formatter.locale = Locale(identifier: "en_US_POSIX")
		formatter.calendar = Calendar(identifier: .gregorian)
		formatter.dateFormat = "yyyy/MM/dd"
		return formatter.string(from: expiration)
	}
	
	private struct RecentItem: Identifiable {
		let id: String
		let app: AppInfoPresentable
		let date: Date
		let signed: Bool
	}
	
	private var _recent: [RecentItem] {
		var items: [RecentItem] = []
		for app in _signedApps.prefix(8) {
			items.append(RecentItem(id: "s-" + (app.uuid ?? UUID().uuidString), app: app, date: app.date ?? .distantPast, signed: true))
		}
		for app in _importedApps.prefix(8) {
			items.append(RecentItem(id: "i-" + (app.uuid ?? UUID().uuidString), app: app, date: app.date ?? .distantPast, signed: false))
		}
		return Array(items.sorted { $0.date > $1.date }.prefix(8))
	}
	
	// MARK: Body
	var body: some View {
		NavigationView {
			ZStack {
				PlusBackground()
				ScrollView(showsIndicators: false) {
					VStack(spacing: 18) {
						_topBar
						_heroTitle
						_certificateHero
						_quickActions
						if !_recent.isEmpty {
							_recentActivity
						}
					}
					.padding(.horizontal, 18)
					.padding(.top, 8)
					.padding(.bottom, 24)
				}
			}
			.navigationBarHidden(true)
		}
		.navigationViewStyle(.stack)
		.sheet(isPresented: $_isSettingsPresenting) {
			SettingsView()
		}
		.onAppear {
			_now = Date()
			_loadDecoded()
		}
		.onChange(of: _storedSelectedCert) { _ in _loadDecoded() }
		.onChange(of: _certificates.count) { _ in _loadDecoded() }
		.onReceive(Timer.publish(every: 60, on: .main, in: .common).autoconnect()) { date in
			_now = date
		}
	}
	
	private func _loadDecoded() {
		if let cert = _selectedCertificate {
			_decoded = Storage.shared.getProvisionFileDecoded(for: cert)
		} else {
			_decoded = nil
		}
	}
	
	private func _open(_ action: PlusRouter.Action) {
		onNavigate(.library)
		DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
			PlusRouter.shared.pending = action
		}
	}
	
	// MARK: Top bar
	private var _topBar: some View {
		HStack(spacing: 10) {
			PlusBrandBadge(size: 34, large: true)
			Spacer()
			Menu {
				Button {
					_open(.importIPA)
				} label: {
					Label(String.localized("Import from Files"), systemImage: "folder")
				}
				Button {
					_open(.importURL)
				} label: {
					Label(String.localized("Import from URL"), systemImage: "globe")
				}
			} label: {
				PlusCircleIcon(symbol: "plus")
			}
			Button {
				_isSettingsPresenting = true
			} label: {
				PlusCircleIcon(symbol: "gearshape.2")
			}
			.buttonStyle(.plain)
		}
	}
	
	// MARK: Greeting
	private var _heroTitle: some View {
		VStack(alignment: .leading, spacing: 4) {
			Text(verbatim: _greeting)
				.font(.system(size: 40, weight: .bold, design: .rounded))
				.foregroundStyle(.primary)
				.fixedSize(horizontal: false, vertical: true)
			Text(verbatim: "متجر متخصص لبرامج تغيير الموقع")
				.font(.system(.subheadline, design: .rounded))
				.foregroundStyle(.secondary)
				.fixedSize(horizontal: false, vertical: true)
		}
		.frame(maxWidth: .infinity, alignment: .leading)
		.padding(.top, 2)
	}
	
	// MARK: Certificate card
	@ViewBuilder
	private var _certificateHero: some View {
		if _selectedCertificate != nil {
			VStack(alignment: .leading, spacing: 14) {
				HStack(alignment: .top, spacing: 12) {
					VStack(alignment: .leading, spacing: 6) {
						Text(verbatim: _isRevoked ? "الشهادة ملغاة" : (_isExpired ? "الشهادة منتهية" : "الشهادة نشطة"))
							.font(.system(.title2, design: .rounded).weight(.bold))
							.foregroundStyle(.white)
							.lineLimit(1)
							.minimumScaleFactor(0.8)
						if let line = _deviceLine {
							Text(verbatim: line)
								.font(.system(size: 11, weight: .medium, design: .monospaced))
								.foregroundStyle(Color.white.opacity(0.75))
								.lineLimit(1)
								.minimumScaleFactor(0.6)
								.environment(\.layoutDirection, .leftToRight)
						}
						Text(verbatim: _isWildcard ? "معرف عام" : "معرف صريح")
							.font(.system(size: 11, weight: .semibold, design: .rounded))
							.foregroundStyle(Color.white.opacity(0.9))
							.padding(.horizontal, 10)
							.padding(.vertical, 4)
							.background(Capsule().fill(Color.white.opacity(0.16)))
					}
					
					Spacer(minLength: 8)
					
					VStack(alignment: .trailing, spacing: 0) {
						Text(verbatim: String(_daysLeft))
							.font(.system(size: 30, weight: .bold, design: .rounded))
							.monospacedDigit()
							.foregroundStyle(.white)
						Text(verbatim: "أيام")
							.font(.system(size: 9, weight: .semibold, design: .rounded))
							.foregroundStyle(Color.white.opacity(0.6))
					}
					.accessibilityElement(children: .ignore)
					.accessibilityLabel(Text(verbatim: "\(_daysLeft) أيام متبقية"))
				}
				
				VStack(spacing: 6) {
					GeometryReader { geo in
						ZStack(alignment: .leading) {
							Capsule().fill(Color.white.opacity(0.13))
							Capsule()
								.fill(
									LinearGradient(
										colors: [Color.white.opacity(0.95), Color(red: 0.67, green: 0.84, blue: 1.0).opacity(0.9)],
										startPoint: .leading,
										endPoint: .trailing
									)
								)
								.frame(width: max(4, geo.size.width * _validity))
						}
					}
					.frame(height: 4)
					
					HStack(spacing: 8) {
						HStack(spacing: 4) {
							Image(systemName: _isRevoked ? "xmark.seal.fill" : "checkmark.seal.fill")
								.font(.system(size: 9, weight: .semibold))
							Text(verbatim: _isRevoked ? "تم الإلغاء من Apple" : "تم التحقق مع Apple")
								.lineLimit(1)
						}
						.foregroundStyle(Color.white.opacity(0.6))
						Spacer(minLength: 8)
						HStack(spacing: 4) {
							Text(verbatim: "تنتهي صلاحيته")
							Text(verbatim: _expiryText)
								.environment(\.layoutDirection, .leftToRight)
						}
						.foregroundStyle(Color.white.opacity(0.7))
						.lineLimit(1)
						.minimumScaleFactor(0.82)
					}
					.font(.system(size: 10.5, weight: .medium, design: .rounded))
				}
			}
			.frame(maxWidth: .infinity, alignment: .leading)
			.padding(18)
			.background(_certificateBackground)
			.overlay(
				RoundedRectangle(cornerRadius: 26, style: .continuous)
					.stroke(
						LinearGradient(
							colors: [Color.white.opacity(0.26), _blue.opacity(0.24), Color.white.opacity(0.05)],
							startPoint: .topLeading,
							endPoint: .bottomTrailing
						),
						lineWidth: 0.9
					)
			)
			.shadow(color: _blue.opacity(0.18), radius: 20, y: 12)
			.accessibilityElement(children: .combine)
		} else {
			VStack(alignment: .leading, spacing: 14) {
				HStack(alignment: .top, spacing: 13) {
					PlusIconBadge(symbol: "key.fill", tint: .accentColor, size: 46)
					VStack(alignment: .leading, spacing: 4) {
						Text(verbatim: "لا توجد شهادة")
							.font(.system(.title3, design: .rounded).weight(.bold))
							.foregroundStyle(.primary)
						Text(verbatim: "أضف شهادة من الإعدادات لتبدأ التوقيع والتثبيت.")
							.font(.system(.caption, design: .rounded))
							.foregroundStyle(.secondary)
							.fixedSize(horizontal: false, vertical: true)
					}
				}
				Button {
					_isSettingsPresenting = true
				} label: {
					Text(verbatim: "فتح الإعدادات")
						.font(.system(.subheadline, design: .rounded).weight(.bold))
						.foregroundStyle(.white)
						.padding(.horizontal, 18)
						.padding(.vertical, 9)
						.background(PlusAccentFill())
						.clipShape(Capsule())
				}
				.buttonStyle(PlusPressStyle())
			}
			.padding(18)
			.frame(maxWidth: .infinity, alignment: .leading)
			.background(PlusCardFill(radius: 26))
		}
	}
	
	private var _certificateBackground: some View {
		GeometryReader { geo in
			ZStack {
				RoundedRectangle(cornerRadius: 26, style: .continuous)
					.fill(LinearGradient(colors: _cardColors, startPoint: .topLeading, endPoint: .bottomTrailing))
				RadialGradient(
					colors: [_blue.opacity(0.32), Color.clear],
					center: .topTrailing,
					startRadius: 4,
					endRadius: geo.size.height * 1.35
				)
				Circle()
					.stroke(Color.white.opacity(0.065), lineWidth: 1)
					.frame(width: geo.size.height * 1.35)
					.position(x: geo.size.width - geo.size.height * 0.10, y: geo.size.height * 0.52)
				Circle()
					.stroke(Color.white.opacity(0.045), lineWidth: 1)
					.frame(width: geo.size.height * 1.0)
					.position(x: geo.size.width - geo.size.height * 0.02, y: geo.size.height * 0.52)
				Image(systemName: "checkmark.seal.fill")
					.font(.system(size: geo.size.height * 0.70, weight: .thin))
					.foregroundStyle(Color.white.opacity(0.035))
					.position(x: geo.size.width - geo.size.height * 0.14, y: geo.size.height * 0.55)
				LinearGradient(
					colors: [Color.white.opacity(0.12), Color.clear],
					startPoint: .topLeading,
					endPoint: .center
				)
			}
			.frame(width: geo.size.width, height: geo.size.height)
			.clipShape(RoundedRectangle(cornerRadius: 26, style: .continuous))
		}
		.allowsHitTesting(false)
	}
	
	private var _cardColors: [Color] {
		if _isRevoked {
			return [
				Color(red: 0.30, green: 0.03, blue: 0.08),
				Color(red: 0.55, green: 0.08, blue: 0.16),
				Color(red: 0.75, green: 0.15, blue: 0.25)
			]
		}
		if _isExpired {
			return [
				Color(red: 0.10, green: 0.12, blue: 0.18),
				Color(red: 0.20, green: 0.24, blue: 0.32),
				Color(red: 0.30, green: 0.35, blue: 0.45)
			]
		}
		return [
			Color(red: 0.02, green: 0.10, blue: 0.28),
			Color(red: 0.05, green: 0.25, blue: 0.62),
			Color(red: 0.08, green: 0.40, blue: 0.78)
		]
	}
	
	// MARK: Quick actions
	private var _quickActions: some View {
		VStack(alignment: .leading, spacing: 10) {
			_sectionLabel("إجراءات سريعة")
			HStack(alignment: .top, spacing: 10) {
				PlusQuickTile(
					title: "تصفح التطبيقات",
					subtitle: "اكتشف التطبيقات",
					symbol: "globe",
					tint: PlusTheme.indigo
				) {
					onNavigate(.apps)
				}
				PlusQuickTile(
					title: "المكتبة",
					subtitle: "تطبيقاتك المستوردة والموقعة",
					symbol: "square.stack.3d.up.fill",
					tint: PlusTheme.mint
				) {
					onNavigate(.library)
				}
			}
			HStack(alignment: .top, spacing: 10) {
				PlusQuickTile(
					title: "استيراد IPA",
					subtitle: "من الملفات",
					symbol: "tray.and.arrow.down.fill",
					tint: .accentColor
				) {
					_open(.importIPA)
				}
				PlusQuickTile(
					title: "من رابط",
					subtitle: "تحميل من URL",
					symbol: "link",
					tint: PlusTheme.cyan
				) {
					_open(.importURL)
				}
			}
		}
	}
	
	// MARK: Recent activity
	private var _recentActivity: some View {
		VStack(alignment: .leading, spacing: 10) {
			_sectionLabel("النشاط الأخير", accessory: "آخر التطبيقات")
			ScrollView(.horizontal, showsIndicators: false) {
				HStack(spacing: 10) {
					ForEach(_recent) { item in
						Button {
							UISelectionFeedbackGenerator().selectionChanged()
							onNavigate(.library)
						} label: {
							VStack(alignment: .leading, spacing: 8) {
								FRAppIconView(app: item.app, size: 44)
								VStack(alignment: .leading, spacing: 2) {
									Text(verbatim: item.app.name ?? "—")
										.font(.system(size: 12.5, weight: .semibold, design: .rounded))
										.foregroundStyle(.primary)
										.lineLimit(1)
									Text(verbatim: _relative(item.date))
										.font(.system(size: 10, weight: .medium, design: .rounded))
										.foregroundStyle(.secondary)
										.lineLimit(1)
								}
								Text(verbatim: item.signed ? "موقّع" : "مستورد")
									.font(.system(size: 9.5, weight: .bold, design: .rounded))
									.foregroundStyle(item.signed ? PlusTheme.mint : Color.accentColor)
									.padding(.horizontal, 8)
									.padding(.vertical, 3)
									.background(
										Capsule().fill((item.signed ? PlusTheme.mint : Color.accentColor).opacity(0.14))
									)
							}
							.frame(width: 134, alignment: .leading)
							.padding(11)
							.background(PlusCardFill(radius: 16))
						}
						.buttonStyle(PlusPressStyle())
					}
				}
				.padding(.horizontal, 1)
				.padding(.vertical, 2)
			}
		}
	}
	
	private func _relative(_ date: Date) -> String {
		let formatter = RelativeDateTimeFormatter()
		formatter.locale = Locale(identifier: "ar-u-nu-latn")
		formatter.unitsStyle = .short
		return formatter.localizedString(for: date, relativeTo: _now)
	}
	
	private func _sectionLabel(_ title: String, accessory: String? = nil) -> some View {
		HStack(alignment: .firstTextBaseline) {
			Text(verbatim: title)
				.font(.system(.headline, design: .rounded).weight(.bold))
				.foregroundStyle(.primary)
			Spacer()
			if let accessory {
				Text(verbatim: accessory)
					.font(.system(.caption, design: .rounded).weight(.medium))
					.foregroundStyle(.secondary)
			}
		}
		.padding(.horizontal, 2)
	}
}
