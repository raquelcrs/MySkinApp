//
//  Catalog.swift
//  MyApp
//
//  Created by Cintia Raquel on 02/12/26.
//

struct FoundationShade {
    let brand: String
    let name: String
    let lab: Lab

    init(brand: String, name: String, hex: UInt32) {
        let c = rgb(hex: hex)
        self.brand = brand
        self.name = name
        self.lab = toLab(r: c.r, g: c.g, b: c.b)
    }
}

let miniCatalog: [FoundationShade] = [
    .init(brand: "Bruna Tavares", name: "BT Skin F10", hex: 0xF5E0CC), // Subtom quente
        .init(brand: "Bruna Tavares", name: "BT Skin F20", hex: 0xF3D7C8), // Subtom frio
        .init(brand: "Bruna Tavares", name: "BT Skin F30", hex: 0xEED2B8), // Subtom neutro
        .init(brand: "Bruna Tavares", name: "BT Skin F40", hex: 0xECCBAE), // Subtom neutro para quente
        .init(brand: "Bruna Tavares", name: "BT Skin F50", hex: 0xE6C5A4), // Subtom oliva / neutro-frio
        .init(brand: "Bruna Tavares", name: "BT Skin F60", hex: 0xE5C096), // Subtom quente amarelado

        // Família Light (Claros a Médio-Claros)
        .init(brand: "Bruna Tavares", name: "BT Skin L10", hex: 0xE4BE99), // Subtom neutro para quente
        .init(brand: "Bruna Tavares", name: "BT Skin L20", hex: 0xE1B69E), // Subtom rosado
        .init(brand: "Bruna Tavares", name: "BT Skin L30", hex: 0xDCB28E), // Subtom neutro
        .init(brand: "Bruna Tavares", name: "BT Skin L40", hex: 0xDAAC82), // Subtom quente amarelado
        .init(brand: "Bruna Tavares", name: "BT Skin L50", hex: 0xD3A77F), // Subtom neutro-quente levemente oliva
        .init(brand: "Bruna Tavares", name: "BT Skin L60", hex: 0xCE9F79), // Subtom neutro

        // Família Medium (Médios)
        .init(brand: "Bruna Tavares", name: "BT Skin M10", hex: 0xCC9A6E), // Subtom quente amarelado
        .init(brand: "Bruna Tavares", name: "BT Skin M20", hex: 0xC69274), // Subtom neutro para frio
        .init(brand: "Bruna Tavares", name: "BT Skin M30", hex: 0xC28D67), // Subtom neutro
        .init(brand: "Bruna Tavares", name: "BT Skin M40", hex: 0xBE875C), // Subtom quente amarelado
        .init(brand: "Bruna Tavares", name: "BT Skin M50", hex: 0xB87E53), // Subtom quente
        .init(brand: "Bruna Tavares", name: "BT Skin M60", hex: 0xB17A52), // Subtom neutro-quente levemente oliva

        // Família Tan (Médio-Escuros)
        .init(brand: "Bruna Tavares", name: "BT Skin T10", hex: 0xAA7353), // Subtom neutro para frio
        .init(brand: "Bruna Tavares", name: "BT Skin T20", hex: 0xA46C48), // Subtom neutro para quente
        .init(brand: "Bruna Tavares", name: "BT Skin T30", hex: 0x9E633D), // Subtom quente amarelado alaranjado
        .init(brand: "Bruna Tavares", name: "BT Skin T40", hex: 0x955D3A), // Subtom neutro levemente amarelado
        .init(brand: "Bruna Tavares", name: "BT Skin T50", hex: 0x8D5637), // Subtom neutro
        .init(brand: "Bruna Tavares", name: "BT Skin T60", hex: 0x845134), // Subtom amarelado oliva

        // Família Deep (Escuros / Retintos)
        .init(brand: "Bruna Tavares", name: "BT Skin D10", hex: 0x7C492B), // Subtom quente amarelado
        .init(brand: "Bruna Tavares", name: "BT Skin D20", hex: 0x734125), // Subtom quente
        .init(brand: "Bruna Tavares", name: "BT Skin D30", hex: 0x6A3821), // Subtom quente avermelhado
        .init(brand: "Bruna Tavares", name: "BT Skin D40", hex: 0x5E331E), // Subtom neutro para quente
        .init(brand: "Bruna Tavares", name: "BT Skin D50", hex: 0x512919), // Subtom quente avermelhado
        .init(brand: "Bruna Tavares", name: "BT Skin D60", hex: 0x422116), // Subtom frio

        // ==========================================
        // MARI MARIA — BASE COVER UP (41 TONS OFICIAIS)
        // ==========================================
        // Tons Claros (MM01 a MM08)
        .init(brand: "Mari Maria", name: "Cover Up MM01N", hex: 0xF6E2CE), // Neutro
        .init(brand: "Mari Maria", name: "Cover Up MM02R", hex: 0xF3D8C8), // Rosado (frio)
        .init(brand: "Mari Maria", name: "Cover Up MM03N", hex: 0xEED0B6), // Neutro
        .init(brand: "Mari Maria", name: "Cover Up MM04A", hex: 0xECC9A5), // Amarelado (quente)
        .init(brand: "Mari Maria", name: "Cover Up MM05N", hex: 0xE7C1A2), // Neutro
        .init(brand: "Mari Maria", name: "Cover Up MM06N", hex: 0xE3BA99), // Neutro
        .init(brand: "Mari Maria", name: "Cover Up MM07O", hex: 0xDFB691), // Oliva
        .init(brand: "Mari Maria", name: "Cover Up MM08A", hex: 0xDCB085), // Amarelado (quente)

        // Tons Médio-Claros (MM09 a MM14)
        .init(brand: "Mari Maria", name: "Cover Up MM09R", hex: 0xD8A78E), // Rosado (frio)
        .init(brand: "Mari Maria", name: "Cover Up MM10N", hex: 0xD4A281), // Neutro
        .init(brand: "Mari Maria", name: "Cover Up MM11A", hex: 0xD09B73), // Amarelado (quente)
        .init(brand: "Mari Maria", name: "Cover Up MM12N", hex: 0xCC956F), // Neutro
        .init(brand: "Mari Maria", name: "Cover Up MM13O", hex: 0xC69069), // Oliva
        .init(brand: "Mari Maria", name: "Cover Up MM14A", hex: 0xC28A5F), // Amarelado (quente)

        // Tons Médios a Médio-Escuros (MM15 a MM25)
        .init(brand: "Mari Maria", name: "Cover Up MM15R", hex: 0xBE8465), // Rosado (frio)
        .init(brand: "Mari Maria", name: "Cover Up MM16N", hex: 0xB97F5C), // Neutro
        .init(brand: "Mari Maria", name: "Cover Up MM17R", hex: 0xB5795B), // Rosado (frio)
        .init(brand: "Mari Maria", name: "Cover Up MM18N", hex: 0xB07552), // Neutro
        .init(brand: "Mari Maria", name: "Cover Up MM19O", hex: 0xAA704C), // Oliva
        .init(brand: "Mari Maria", name: "Cover Up MM20A", hex: 0xA56B44), // Amarelado (quente)
        .init(brand: "Mari Maria", name: "Cover Up MM21O", hex: 0x9F6643), // Oliva
        .init(brand: "Mari Maria", name: "Cover Up MM22A", hex: 0x9A603C), // Amarelado (quente)
        .init(brand: "Mari Maria", name: "Cover Up MM23R", hex: 0x945B40), // Rosado (frio)
        .init(brand: "Mari Maria", name: "Cover Up MM24N", hex: 0x8F5639), // Neutro
        .init(brand: "Mari Maria", name: "Cover Up MM25A", hex: 0x8A5132), // Amarelado (quente)

        // Tons Escuros a Retintos (MM26 a MM41)
        .init(brand: "Mari Maria", name: "Cover Up MM26V", hex: 0x844B32), // Avermelhado
        .init(brand: "Mari Maria", name: "Cover Up MM27O", hex: 0x7E482E), // Oliva
        .init(brand: "Mari Maria", name: "Cover Up MM28R", hex: 0x79432F), // Rosado (frio)
        .init(brand: "Mari Maria", name: "Cover Up MM29A", hex: 0x743F26), // Amarelado (quente)
        .init(brand: "Mari Maria", name: "Cover Up MM30O", hex: 0x6E3B25), // Oliva
        .init(brand: "Mari Maria", name: "Cover Up MM31A", hex: 0x693720), // Amarelado (quente)
        .init(brand: "Mari Maria", name: "Cover Up MM32V", hex: 0x633220), // Avermelhado
        .init(brand: "Mari Maria", name: "Cover Up MM33V", hex: 0x5D2E1D), // Avermelhado
        .init(brand: "Mari Maria", name: "Cover Up MM34N", hex: 0x572B1B), // Neutro
        .init(brand: "Mari Maria", name: "Cover Up MM35N", hex: 0x512718), // Neutro
        .init(brand: "Mari Maria", name: "Cover Up MM36O", hex: 0x4B2416), // Oliva
        .init(brand: "Mari Maria", name: "Cover Up MM37N", hex: 0x452114), // Neutro
        .init(brand: "Mari Maria", name: "Cover Up MM38V", hex: 0x3F1C13), // Avermelhado
        .init(brand: "Mari Maria", name: "Cover Up MM39O", hex: 0x391A11), // Oliva
        .init(brand: "Mari Maria", name: "Cover Up MM40V", hex: 0x33160F), // Avermelhado
        .init(brand: "Mari Maria", name: "Cover Up MM41N", hex: 0x2C130D), // Neutro

        // ==========================================
        // BOCA ROSA — BASE STICK PELE (50 TONS OFICIAIS)
        // ==========================================
        .init(brand: "Boca Rosa", name: "BR01", hex: 0xEADAC7),
        .init(brand: "Boca Rosa", name: "BR02", hex: 0xE7D5B8),
        .init(brand: "Boca Rosa", name: "BR03", hex: 0xE0D2C2),
        .init(brand: "Boca Rosa", name: "BR04", hex: 0xE8D4AC),
        .init(brand: "Boca Rosa", name: "BR05", hex: 0xE5CEB8),
        .init(brand: "Boca Rosa", name: "BR06", hex: 0xE8CBB8),
        .init(brand: "Boca Rosa", name: "BR07", hex: 0xDFC9A3),
        .init(brand: "Boca Rosa", name: "BR08", hex: 0xE2C1AD),
        .init(brand: "Boca Rosa", name: "BR09", hex: 0xDFBEAA),
        .init(brand: "Boca Rosa", name: "BR10", hex: 0xE2C799),

            // Linha 2: BR11 a BR20
        .init(brand: "Boca Rosa", name: "BR11", hex: 0xCBB5A6),
        .init(brand: "Boca Rosa", name: "BR12", hex: 0xD9C09A),
        .init(brand: "Boca Rosa", name: "BR13", hex: 0xD3B4A4),
        .init(brand: "Boca Rosa", name: "BR14", hex: 0xD3B18A),
        .init(brand: "Boca Rosa", name: "BR15", hex: 0xD2A88E),
        .init(brand: "Boca Rosa", name: "BR16", hex: 0xC8A781),
        .init(brand: "Boca Rosa", name: "BR17", hex: 0xD4AC96),
        .init(brand: "Boca Rosa", name: "BR18", hex: 0xCEAA81),
        .init(brand: "Boca Rosa", name: "BR19", hex: 0xCBA383),
        .init(brand: "Boca Rosa", name: "BR20", hex: 0xC79E73),

            // Linha 3: BR21 a BR30
        .init(brand: "Boca Rosa", name: "BR21", hex: 0xB89C92),
        .init(brand: "Boca Rosa", name: "BR22", hex: 0xA88473),
        .init(brand: "Boca Rosa", name: "BR23", hex: 0xB38B64),
        .init(brand: "Boca Rosa", name: "BR24", hex: 0xBA9374),
        .init(brand: "Boca Rosa", name: "BR25", hex: 0xAE8366),
        .init(brand: "Boca Rosa", name: "BR26", hex: 0xB38B5A),
        .init(brand: "Boca Rosa", name: "BR27", hex: 0xBD905D),
        .init(brand: "Boca Rosa", name: "BR28", hex: 0xBA8E63),
        .init(brand: "Boca Rosa", name: "BR29", hex: 0xC39255),
        .init(brand: "Boca Rosa", name: "BR30", hex: 0x9C724A),

            // Linha 4: BR31 a BR40
        .init(brand: "Boca Rosa", name: "BR31", hex: 0xBA8844),
        .init(brand: "Boca Rosa", name: "BR32", hex: 0xAE8053),
        .init(brand: "Boca Rosa", name: "BR33", hex: 0xB48144),
        .init(brand: "Boca Rosa", name: "BR34", hex: 0x9B6D47),
        .init(brand: "Boca Rosa", name: "BR35", hex: 0xA06F45),
        .init(brand: "Boca Rosa", name: "BR36", hex: 0x93653E),
        .init(brand: "Boca Rosa", name: "BR37", hex: 0x9A6E4D),
        .init(brand: "Boca Rosa", name: "BR38", hex: 0x8E6037),
        .init(brand: "Boca Rosa", name: "BR39", hex: 0x7A4F34),
        .init(brand: "Boca Rosa", name: "BR40", hex: 0x855635),

            // Linha 5: BR41 a BR50
        .init(brand: "Boca Rosa", name: "BR41", hex: 0x915D2E),
        .init(brand: "Boca Rosa", name: "BR42", hex: 0x88572D),
        .init(brand: "Boca Rosa", name: "BR43", hex: 0x7C4D2A),
        .init(brand: "Boca Rosa", name: "BR44", hex: 0x764829),
        .init(brand: "Boca Rosa", name: "BR45", hex: 0x6E4025),
        .init(brand: "Boca Rosa", name: "BR46", hex: 0x4B3025),
        .init(brand: "Boca Rosa", name: "BR47", hex: 0x563628),
        .init(brand: "Boca Rosa", name: "BR48", hex: 0x4B2F22),
        .init(brand: "Boca Rosa", name: "BR49", hex: 0x39231D),
        .init(brand: "Boca Rosa", name: "BR50", hex: 0x321F1C),
        ]
