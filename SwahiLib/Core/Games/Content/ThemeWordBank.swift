//
//  ThemeWordBank.swift
//  SwahiLib
//
//  Hand-picked word lists for the themed word searches.
//

import Foundation

enum ThemeWordBank {
    static func words(for theme: SudokuTheme) -> [(word: String, clue: String)] {
        switch theme {
            case .random: return []
            case .animals: return animals
            case .food: return food
            case .family: return family
            case .nature: return nature
            case .verbs: return verbs
            case .numbers: return numbers
        }
    }

    private static let animals: [(word: String, clue: String)] = [
        ("SIMBA", "Mfalme wa wanyama"),
        ("TEMBO", "Mnyama mkubwa mwenye mkonga"),
        ("TWIGA", "Mnyama mwenye shingo ndefu"),
        ("NYOKA", "Mnyama atambaaye"),
        ("PAKA", "Mnyama wa nyumbani apendaye kula panya"),
        ("MBWA", "Rafiki wa mwanadamu, hulinda nyumba"),
        ("SAMAKI", "Mnyama aishiye majini"),
        ("NDEGE", "Mnyama arukaye angani"),
        ("SUNGURA", "Mnyama mdogo mwenye masikio marefu"),
        ("CHUI", "Mnyama anayekula nyama ambaye anafanana na paka mkubwa"),
    ]

    private static let food: [(word: String, clue: String)] = [
        ("UGALI", "Chakula kikuu cha unga"),
        ("WALI", "Mchele uliopikwa"),
        ("NYAMA", "Chakula kitokanacho na mnyama"),
        ("MBOGA", "Chakula cha majani"),
        ("MAHARAGE", "Aina ya kunde"),
        ("SAMAKI", "Chakula kitokanacho na baharini/mtoni"),
        ("NDIZI", "Tunda refu la manjano"),
        ("CHAI", "Kinywaji cha moto"),
        ("MAJI", "Kinywaji muhimu kwa uhai"),
        ("SUKARI", "Kitamu kiongezwacho kwenye chai"),
    ]

    private static let family: [(word: String, clue: String)] = [
        ("MAMA", "Mzazi wa kike"),
        ("BABA", "Mzazi wa kiume"),
        ("KAKA", "Ndugu wa kiume mkubwa"),
        ("DADA", "Ndugu wa kike"),
        ("BIBI", "Mama wa mzazi"),
        ("BABU", "Baba wa mzazi"),
        ("MTOTO", "Mtu ambaye hajatimiza umri wa utu uzima"),
        ("SHANGAZI", "Dada wa baba"),
        ("MJOMBA", "Kaka wa mama"),
        ("FAMILIA", "Jamaa ya watu wanaoishi pamoja yenye baba, mama na watoto"),
    ]

    private static let nature: [(word: String, clue: String)] = [
        ("MTI", "Mmea mkubwa wenye shina"),
        ("MLIMA", "Ardhi iliyoinuka juu sana"),
        ("MTO", "Maji yatiririkayo"),
        ("BAHARI", "Maji mengi yenye chumvi"),
        ("JUA", "Nuru ya mchana angani"),
        ("MWEZI", "Nuru ya usiku angani"),
        ("ANGA", "Nafasi juu ya ardhi"),
        ("MVUA", "Maji yaangukayo kutoka mawinguni"),
        ("UPEPO", "Hewa inayovuma"),
        ("MSITU", "Eneo lenye miti mingi"),
    ]

    private static let verbs: [(word: String, clue: String)] = [
        ("KULA", "Kitendo cha kutafuna chakula kinywani na kukimeza"),
        ("KUNYWA", "Kitendo cha kutia kitu cha majimaji kinywani na kukimeza"),
        ("KUSOMA", "Kitendo cha kuelewa yaliyoandikwa kwa kutamka au kupitisha macho"),
        ("KUANDIKA", "Kitendo cha kuchora herufi kwa kutumia kalamu"),
        ("KUCHEZA", "Kitendo cha kufanya jambo la kuchangamsha mwili kwa sababu ya kujifurahisha"),
        ("KULALA", "Kitendo cha kujinyosha mahali kwa mfano kitandani ili kupata usingizi"),
        ("KUKIMBIA", "Kitendo cha kwenda mbio, enda kwa kasi"),
        ("KUOGELEA", "Kitendo cha kuelea/kutembea majini"),
        ("KUIMBA", "Kitendo cha kutamka maneno kwa kufuata mahadhi fulani kwa sauti"),
        ("KUPIKA", "Kitendo cha kuandaa chakula"),
    ]

    private static let numbers: [(word: String, clue: String)] = [
        ("MOJA", "Nambari 1"),
        ("MBILI", "Nambari 2"),
        ("TATU", "Nambari 3"),
        ("NNE", "Nambari 4"),
        ("TANO", "Nambari 5"),
        ("SITA", "Nambari 6"),
        ("SABA", "Nambari 7"),
        ("NANE", "Nambari 8"),
        ("TISA", "Nambari 9"),
        ("KUMI", "Nambari 10"),
    ]
}
