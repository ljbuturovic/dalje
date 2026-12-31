import SwiftUI
#if os(iOS)
import UIKit
#endif

@main struct DaljeApp: App {
    var body: some Scene { WindowGroup { Dashboard() } }
}

let ink = Color(red: 0.065, green: 0.16, blue: 0.28)
let sun = Color(red: 1, green: 0.82, blue: 0.3)
let paper = Color(red: 0.97, green: 0.97, blue: 0.95)

struct Dashboard: View {
    @Environment(\.colorScheme) private var scheme
    private var dark: Bool { scheme == .dark }
    private var textColor: Color { dark ? Color(red: 0.92, green: 0.96, blue: 1) : ink }
    private var canvas: Color { dark ? Color(red: 0.04, green: 0.075, blue: 0.13) : paper }
    private var field: Color { dark ? Color(red: 0.11, green: 0.18, blue: 0.27) : .white }

    private func cardColor(_ time: Bool) -> Color {
        if dark {
            return time ? Color(red: 0.13, green: 0.26, blue: 0.34)
                        : Color(red: 0.12, green: 0.22, blue: 0.43)
        }
        return time ? Color(red: 0.79, green: 0.88, blue: 0.97)
                    : Color(red: 0.16, green: 0.33, blue: 0.64)
    }

#if os(iOS)
    @AppStorage("count") var count = 0
    @AppStorage("minutes") var minutes = 0
    @AppStorage("first") var first = "Count 1"
    @AppStorage("second") var second = "Time 1"
    @AppStorage("count2") var count2 = 0
    @AppStorage("minutes2") var minutes2 = 0
    @AppStorage("third") var third = "Count 2"
    @AppStorage("fourth") var fourth = "Time 2"
    @AppStorage("timeModes") var timeModes = 0b1010
#else
    @State var count = 0
    @State var minutes = 0
    @State var first = "Count 1"
    @State var second = "Time 1"
    @State var count2 = 0
    @State var minutes2 = 0
    @State var third = "Count 2"
    @State var fourth = "Time 2"
    @State var timeModes = 0b1010
#endif
    @State private var showingAbout = false
    @State var editing = 0
    @State var name = ""
    @State var value = ""

    var body: some View {
        ZStack {
            canvas.ignoresSafeArea()
            if showingAbout {
                about
            } else if editing == 0 {
                GeometryReader { g in
                    let h = min(175, max(103, (g.size.height - 132)/4))
                    VStack(spacing: 12) {
                        HStack {
                            Text("Dalje").font(.system(size: 38, weight: .bold))
                            Spacer()
                            Button(action: { showingAbout = true }) {
                                HStack(spacing: 14) {
                                    emblem
                                    Image(systemName: "info.circle").font(.system(size: 21))
                                }.frame(height: 48).contentShape(Rectangle())
                            }.accessibilityLabel("About Dalje, privacy and support")
                        }.padding(.horizontal, 6).frame(height:64)
                        card(1, $first, $count, h, g.size.width)
                        card(3, $third, $count2, h, g.size.width)
                        card(2, $second, $minutes, h, g.size.width)
                        card(4, $fourth, $minutes2, h, g.size.width)
                    }.padding(.horizontal,20).frame(width:g.size.width,height:g.size.height)
                }
            } else {
                VStack(alignment:.leading,spacing:18) {
                    Text(!isTime(editing) ? "Edit count" : "Edit time").font(.largeTitle.bold())
                    Text("Name")
                    TextField(defaultName,text:$name)
                        .padding().background(field).cornerRadius(14)
                    Text(!isTime(editing) ? "Starting value" : "Starting time in minutes")
                    TextField("0",text:$value)
#if os(iOS)
                        .keyboardType(.numbersAndPunctuation)
#endif
                        .padding().background(field).cornerRadius(14)
                    if Int(value) == nil { Text("Enter a whole number.") }
                    HStack {
                        Button("Cancel") { editing = 0 }
                        Spacer()
                        Button(action: save) {
                            Text("Save").bold().foregroundColor(ink).padding(.horizontal,32).padding(.vertical,16)
                                .background(sun).cornerRadius(24)
                        }.disabled(Int(value) == nil)
                    }
                }.padding(26)
            }
        }.foregroundColor(textColor).buttonStyle(.plain)
    }

    private var emblem: some View {
        ZStack {
            Circle().fill(sun).frame(width: 33,height: 33).offset(y: -6)
            Path { p in
                for row in 0..<3 {
                    let y = CGFloat(25 + row*6)
                    p.move(to: CGPoint(x: 1,y: y))
                    for i in 0..<3 {
                        let x = CGFloat(1+i*18)
                        p.addCurve(to: CGPoint(x:x+18,y:y), control1: CGPoint(x:x+7,y:y-7), control2: CGPoint(x:x+11,y:y+7))
                    }
                }
            }.stroke(textColor,lineWidth: 2.6)
        }.frame(width:56,height:44)
    }

    private var versionLabel: String {
#if os(iOS)
        let info = Bundle.main.infoDictionary
        let version = info?["CFBundleShortVersionString"] as? String ?? "1.0"
        let build = info?["CFBundleVersion"] as? String ?? ""
        return "Version \(version) (\(build))"
#else
        return "Version 1.0"
#endif
    }

    private var about: some View {
        VStack(spacing: 0) {
            HStack {
                Spacer()
                Button(action: { showingAbout = false }) {
                    Text("Done").bold().foregroundColor(ink)
                        .padding(.horizontal, 22).frame(height: 44)
                        .background(sun).cornerRadius(22)
                }
            }.padding(.horizontal, 22).padding(.vertical, 12)
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    emblem.accessibilityHidden(true)
                    Text("About Dalje").font(.largeTitle.bold())
                    Text(versionLabel).font(.subheadline).foregroundColor(textColor.opacity(0.78))
                    Text("Keep your place in a playlist, a series or a long interview. Each of your four counters can track a number or a time.")
                    Text("Dalje saves your counters on this iPhone. No account is required.")
                    resource("Privacy Policy", "privacy.html")
                    resource("Support", "")
                }.padding(24)
            }
        }
    }

    private func resource(_ title: String, _ path: String) -> some View {
        Link(destination: URL(string: "https://ljbuturovic.github.io/dalje/" + path)!) {
            HStack {
                Text(title).bold()
                Spacer()
                Image(systemName: "arrow.up.right")
            }.padding(18).background(field).cornerRadius(16)
        }
    }

    func save() {
        guard let n = Int(value) else { return }
        let label = name.isEmpty ? defaultName : String(name.prefix(30))
        switch editing {
        case 1: first = label; count = n
        case 2: second = label; minutes = n
        case 3: third = label; count2 = n
        case 4: fourth = label; minutes2 = n
        default: break
        }
        editing = 0
    }

    var defaultName: String {
        availableName(forTime: isTime(editing), excluding: editing)
    }

    func isTime(_ id: Int) -> Bool {
        timeModes & (1 << (id - 1)) != 0
    }

    func availableName(forTime time: Bool, excluding id: Int) -> String {
        let names = ["", first, second, third, fourth]
        let prefix = time ? "Time " : "Count "
        var index = 1
        while (1...4).contains(where: { $0 != id && names[$0] == prefix + String(index) }) {
            index += 1
        }
        return prefix + String(index)
    }

    func toggleMode(_ id: Int, _ title: Binding<String>) {
        let oldPrefix = isTime(id) ? "Time " : "Count "
        let automatic = (1...4).contains { title.wrappedValue == oldPrefix + String($0) }
        timeModes ^= 1 << (id - 1)
        if automatic {
            title.wrappedValue = availableName(forTime: isTime(id), excluding: id)
        }
        feedback()
    }

    func feedback() {
#if os(iOS)
        UIImpactFeedbackGenerator(style: .heavy).impactOccurred()
#endif
    }

    func pad(_ n: UInt) -> String { (n < 10 ? "0" : "") + String(n) }
    func timeColumn(_ digits: String, _ unit: String) -> some View {
        VStack(spacing: 0) {
            Text(digits)
            Text(unit)
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(textColor.opacity(0.72))
        }
    }

    func timeReadout(_ value: Int, height: CGFloat, width: CGFloat) -> some View {
        let hours = pad(value.magnitude / 60)
        let minutes = pad(value.magnitude % 60)
        let units = CGFloat(hours.count + 2) * 0.64 + (value < 0 ? 1.1 : 0.32)
        let size = min(48, (height * 0.89 - 59) / 1.22, max(8, width / units))
        return HStack(alignment: .top, spacing: 0) {
            if value < 0 { Text("−") }
            timeColumn(hours, "hrs")
            Text(":")
            timeColumn(minutes, "min")
        }
        .font(.system(size: size, weight: .medium))
        .monospacedDigit().lineLimit(1).minimumScaleFactor(0.15)
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel((value < 0 ? "Minus " : "") + hours + " hours, " + minutes + " minutes")
    }

    func card(_ id: Int, _ title: Binding<String>, _ number: Binding<Int>, _ h: CGFloat, _ width: CGFloat) -> some View {
        let time = isTime(id)
        let label = title.wrappedValue
        let current = number.wrappedValue
        let fg = time ? textColor : Color.white
        let side = min(60,max(44,h*0.4))
        return VStack(spacing:0) {
            HStack(spacing: 6) {
                Button(action: { toggleMode(id, title) }) {
                    Image(systemName: time ? "clock" : "number")
                        .font(.system(size: 19, weight: .medium))
                        .frame(width:36,height:36).background(fg.opacity(0.1)).clipShape(Circle())
                        .frame(width:44,height:44).contentShape(Rectangle())
                }.accessibilityLabel("Switch " + label + (time ? " to count" : " to time"))
                Button(action: {
                    name = label
                    value = String(current)
                    editing = id
                }) {
                    HStack {
                        Text(label).font(.system(size:21,weight:.semibold)).lineLimit(1)
                        Spacer()
                        Image(systemName:"pencil").font(.system(size:18))
                            .frame(width:36,height:36).background(fg.opacity(0.1)).clipShape(Circle())
                    }.frame(height:44).contentShape(Rectangle())
                }.accessibilityLabel("Edit " + label)
            }
            Spacer(minLength:0)
            HStack(spacing: 8) {
                control(-1, number, label, time, fg, side)
                if time {
                    timeReadout(current, height: h, width: width - 92 - 2 * side)
                } else {
                    Text(String(current))
                        .font(.system(size:min(56,h*0.36),weight:.medium))
                        .monospacedDigit().lineLimit(1).minimumScaleFactor(0.15)
                        .frame(maxWidth:.infinity)
                }
                control(1, number, label, time, fg, side)
            }
            Spacer(minLength:0)
        }.foregroundColor(fg).padding(.horizontal,18).padding(.vertical,min(12,h*0.055))
        .frame(height:h)
        .background(cardColor(time))
        .cornerRadius(26)
    }

    func control(_ step: Int, _ number: Binding<Int>, _ label: String,
                 _ time: Bool, _ fg: Color, _ side: CGFloat) -> some View {
        AcceleratingButton(side: side, action: {
            let result = number.wrappedValue.addingReportingOverflow(step)
            guard !result.overflow else { return false }
            number.wrappedValue = result.partialValue
            feedback()
            return true
        }) {
            Image(systemName: step == 1 ? "plus" : "minus")
                .font(.system(size:24,weight:.medium))
                .foregroundColor(step == 1 ? ink : fg)
                .frame(width:side,height:side)
                .background(step == 1 ? sun : Color.white.opacity(time && !dark ? 0.72 : 0.18))
                .clipShape(Circle())
        }.accessibilityLabel((step == 1 ? "Increase " : "Decrease ") + label + (time ? " by one minute" : " by one"))
    }
}

private struct AcceleratingButton<Label: View>: View {
    let side: CGFloat
    let action: () -> Bool
    @ViewBuilder let label: () -> Label
    @GestureState private var touching = false
    @State private var active = false
    @State private var cancelled = false
#if os(iOS)
    @Environment(\.scenePhase) private var phase
#endif

    var body: some View {
        label()
            .contentShape(Rectangle())
            .opacity(active ? 0.72 : 1)
            .gesture(DragGesture(minimumDistance: 0)
                .updating($touching) { _, state, _ in state = true }
                .onChanged { event in
                    guard !cancelled else { return }
                    let bounds = CGRect(x: 0, y: 0, width: side, height: side)
                    guard bounds.insetBy(dx: -8, dy: -8).contains(event.location) else {
                        stop()
                        return
                    }
                    if !active {
                        active = action()
                        cancelled = !active
                    }
                }
                .onEnded { _ in resetPress() })
            .onChange(of: touching) { down in
                if !down { resetPress() }
            }
#if os(iOS)
            .onChange(of: phase) { next in
                if next != .active && touching { stop() }
            }
#endif
            .task(id: active) {
                guard active else { return }
                var delay: UInt64 = 500
                var interval: UInt64 = 250
                while active {
                    do { try await Task.sleep(nanoseconds: delay * 1_000_000) }
                    catch { return }
                    guard !Task.isCancelled, active else { return }
                    guard action() else { stop(); return }
                    delay = interval
                    interval = max(83, interval * 9 / 10)
                }
            }
            .accessibilityAddTraits(.isButton)
            .accessibilityAction { _ = action() }
    }

    private func resetPress() {
        active = false
        cancelled = false
    }

    private func stop() {
        active = false
        cancelled = true
    }
}
