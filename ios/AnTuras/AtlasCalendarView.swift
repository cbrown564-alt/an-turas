import SwiftUI
import UIKit

struct AtlasCalendarRitual {
    let month: Int
    let context: String
    let title: String
    let ga: String
    let en: String
    let sound: String
    let invitation: String

    static func current(date: Date = Date(), calendar: Calendar = .current) -> AtlasCalendarRitual {
        let month = calendar.component(.month, from: date)
        return all.first(where: { $0.month == month }) ?? all[0]
    }

    static let all: [AtlasCalendarRitual] = [
        .init(month: 1, context: "January · the turning year", title: "A word carried onward", ga: "Is buaine focal ná toice an tsaoil.", en: "A word outlasts the wealth of the world.", sound: "iss boo-in-eh fuk-ul naw tuk-eh un tay-il", invitation: "Return to one word whose story you still remember."),
        .init(month: 2, context: "February · Imbolc and first spring", title: "Begin the turn softly", ga: "Tús maith leath na hoibre.", en: "A good beginning is half the work.", sound: "toos mah lyah nuh hib-reh", invitation: "Say one Irish place-name aloud as the days begin to lengthen."),
        .init(month: 3, context: "March · Seachtain na Gaeilge", title: "Strength is shared", ga: "Ní neart go cur le chéile.", en: "There is no strength without joining together.", sound: "nee nyart guh kur leh khay-leh", invitation: "Use one familiar Irish line beyond the lesson today."),
        .init(month: 4, context: "April · longer light", title: "A little carries far", ga: "Is fearr Gaeilge bhriste ná Béarla cliste.", en: "Broken Irish is better than clever English.", sound: "iss fyahr gwayl-geh vrish-teh naw bayr-luh klish-teh", invitation: "Speak one imperfect line out loud without waiting to be fluent."),
        .init(month: 5, context: "May · Bealtaine", title: "Company shortens the road", ga: "Giorraíonn beirt bóthar.", en: "Two people shorten a road.", sound: "gir-ee-un bert boh-har", invitation: "Return to a county route and say one word for land or water aloud."),
        .init(month: 6, context: "June · midsummer light", title: "Speech keeps a language alive", ga: "Beatha teanga í a labhairt.", en: "The life of a language is to speak it.", sound: "bah-ha tyang-uh ee uh low-irt", invitation: "Who helped you hear or speak your first words of Irish?"),
        .init(month: 7, context: "July · high summer", title: "Every beginning starts small", ga: "Bíonn gach tosach lag.", en: "Every beginning is weak.", sound: "bee-un gokh tuss-ukh log", invitation: "Revisit a word that once felt unfamiliar and hear how steady it has become."),
        .init(month: 8, context: "August · Lúnasa", title: "Patience ripens the work", ga: "An té a bhíonn siúlach, bíonn sé scéalach.", en: "The one who travels has stories to tell.", sound: "un tay uh vee-un shoo-lukh, bee-un shay shkay-lukh", invitation: "Open a place on the map and trace the Irish inside its name."),
        .init(month: 9, context: "September · gathering in", title: "Small drops fill the measure", ga: "Is iomaí braon a dhéanann abhainn.", en: "Many a drop makes a river.", sound: "iss um-ee brayn uh yay-nun ow-in", invitation: "Name one person, source or place behind a word you now carry."),
        .init(month: 10, context: "October · Samhain approaches", title: "Memory outlives the season", ga: "Ní hé lá na gaoithe lá na scolb.", en: "A windy day is not the day for thatching.", sound: "nee hay law nuh gwee-heh law nuh skul-ub", invitation: "Return to a surviving stone, charter or harbour before winter draws in."),
        .init(month: 11, context: "November · the dark of the year", title: "Every tide turns again", ga: "Níl tuile dá mhéad nach dtránn.", en: "There is no tide so great that it does not ebb.", sound: "neel til-eh daw vayd nokh drawn", invitation: "Hold one sea or river word from the stories in quiet memory today."),
        .init(month: 12, context: "December · shortest light", title: "Stay in one another’s shelter", ga: "Ar scáth a chéile a mhaireann na daoine.", en: "People live in one another’s shelter.", sound: "er skaw a khay-leh a wir-en na dee-neh", invitation: "Close the year with one story you want to carry forward."),
    ]
}

struct AtlasCalendarView: View {
    @EnvironmentObject private var atlas: AtlasPrototypeModel
    @State private var now = Date()

    private var ritual: AtlasCalendarRitual { .current(date: now) }
    private var dayKey: String {
        let components = Calendar.current.dateComponents([.year, .month, .day], from: now)
        return String(format: "%04d-%02d-%02d", components.year ?? 0, components.month ?? 0, components.day ?? 0)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: EditorialLayout.sectionGap) {
                VStack(alignment: .leading, spacing: 14) {
                    Text(ritual.title)
                        .font(.system(.largeTitle, design: .serif, weight: .semibold))
                        .foregroundStyle(Theme.ink).accessibilityAddTraits(.isHeader)
                    Text(ritual.context).font(.body).foregroundStyle(Theme.inkSoft)
                    AtlasAudioLine(ga: ritual.ga, en: ritual.en, sound: ritual.sound)
                    Text(ritual.invitation)
                        .font(.body)
                        .foregroundStyle(Theme.ink)
                        .lineSpacing(4)
                    Button {
                        atlas.markCalendarDayVisited(dayKey)
                        Haptics.chisel()
                    } label: {
                        Label {
                            Text(atlas.hasVisitedCalendarDay(dayKey) ? "Carried today" : "Carry this today")
                        } icon: {
                            if atlas.hasVisitedCalendarDay(dayKey) {
                                FadaTick(size: 20)
                            } else {
                                Image(systemName: "leaf")
                            }
                        }
                        .font(.headline)
                        .foregroundStyle(Theme.moss)
                        .frame(maxWidth: .infinity, minHeight: 44)
                    }
                    .buttonStyle(CarvePress())
                    .disabled(atlas.hasVisitedCalendarDay(dayKey))
                }
                EditorialRule()
                Text("Through the year")
                    .font(.system(.title2, design: .serif, weight: .semibold))
                    .foregroundStyle(Theme.ink).accessibilityAddTraits(.isHeader)

                YearWheel(today: now)
                    .frame(maxWidth: .infinity)

                calendarMoment(month: "March", title: "Seachtain na Gaeilge", detail: "Make room for a little Irish in everyday life.")
                EditorialRule()
                calendarMoment(month: "17 March", title: "Lá Fhéile Pádraig", detail: "Return to a familiar story, wherever you are.")
                EditorialRule()
                calendarMoment(month: "31 October", title: "Samhain", detail: "Revisit a story as the evenings draw in.")

                VStack(alignment: .leading, spacing: 8) {
                    EditorialContextLabel(text: "No missed days", color: Theme.moss)
                    Text("The calendar opens again whenever you do.")
                        .font(.system(.title2, design: .serif, weight: .semibold))
                        .foregroundStyle(Theme.ink)
                    Text("A visit can be as small as listening to one line.")
                        .font(.body)
                        .foregroundStyle(Theme.inkSoft)
                }
            }
            .padding(EditorialLayout.pageInset)
            .padding(.bottom, 34)
            .frame(maxWidth: EditorialLayout.readingWidth)
            .frame(maxWidth: .infinity)
        }
        .background(Theme.bg.ignoresSafeArea())
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.significantTimeChangeNotification)) { _ in
            now = Date()
        }
    }

    private func calendarMoment(month: String, title: String, detail: String) -> some View {
        HStack(alignment: .top, spacing: 14) {
            Text(month)
                .font(.caption.monospaced().weight(.semibold))
                .foregroundStyle(Theme.lichen)
                .frame(width: 72, alignment: .leading)
            VStack(alignment: .leading, spacing: 4) {
                Text(title).font(.headline).foregroundStyle(Theme.ink)
                Text(detail).font(.subheadline).foregroundStyle(Theme.inkSoft)
            }
        }
        .accessibilityElement(children: .combine)
    }
}
