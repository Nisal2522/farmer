import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

import 'osp_card_model.dart';

class OspController extends GetxController {
  final cards = <OspCardModel>[].obs;
  final expandedIndexes = <int>{}.obs;
  final selectedStatusFilter = 'All'.obs;
  final selectedCardIndex = (-1).obs;
  final isSplitView = false.obs;

  /// OSP section shown under the page title (sample value until the API sends it).
  final sectionName = '139235 • v3 04 Storage and Inventory Management';

  @override
  void onInit() {
    super.onInit();
    loadFromJson(_defaultOspJson);
  }

  void loadFromJson(String jsonString) {
    try {
      final decoded = jsonDecode(jsonString);
      if (decoded is! List) return;

      final parsed =
          decoded
              .whereType<Map<String, dynamic>>()
              .map(OspCardModel.fromJson)
              .toList()
            ..sort((a, b) => a.index.compareTo(b.index));

      cards.assignAll(parsed);
      if (parsed.isNotEmpty) {
        selectedCardIndex.value = parsed.first.index;
      }
    } catch (exception) {
      debugPrint('osp_controller: $exception');
    }
  }

  void toggleViewMode() {
    isSplitView.toggle();
  }

  void selectCard(int index) {
    selectedCardIndex.value = index;
  }

  OspCardModel? get selectedCard {
    final visible = filteredCards;
    for (final card in visible) {
      if (card.index == selectedCardIndex.value) {
        return card;
      }
    }
    return visible.isNotEmpty ? visible.first : null;
  }

  List<OspCardModel> get filteredCards {
    final filter = selectedStatusFilter.value;
    if (filter == 'All') return cards;
    return cards.where((card) => card.status.toLowerCase() == filter.toLowerCase()).toList();
  }

  List<String> get availableStatuses {
    final statuses = <String>{'All'};
    for (final card in cards) {
      if (card.status.isNotEmpty) {
        statuses.add(card.status);
      }
    }
    return statuses.toList();
  }

  bool isExpanded(int index) => expandedIndexes.contains(index);

  void toggleCard(int index) {
    if (expandedIndexes.contains(index)) {
      expandedIndexes.remove(index);
    } else {
      expandedIndexes.add(index);
    }
  }

  bool get areAllExpanded =>
      filteredCards.isNotEmpty && filteredCards.every((card) => expandedIndexes.contains(card.index));

  void toggleExpandAll() {
    if (areAllExpanded) {
      expandedIndexes.clear();
    } else {
      expandedIndexes.assignAll(filteredCards.map((c) => c.index));
    }
  }

  void setStatusFilter(String status) {
    selectedStatusFilter.value = status;
  }

  static const String _defaultOspJson = r'''
[
  {
    "CARD_NAME": "Traceability and Lot Systems",
    "SUMMERY": "Organic farm plot verified during field inspection. All buffer zones, storage areas, and harvest records meet certification standards with good lot tracking and clean equipment maintenance throughout.",
    "INDEX": 1,
    "STATUS": "Documented",
    "FORMAT": [
      {
        "TYPE": "LST",
        "DATA": [
          {
            "lot numbering system": "Lot number system- 1\n\nLot No. - SG-20-21001\nSG – Star Global\n20 - Crop Year\n21 - Calendar Year\n001 - Serial No.",
            "reference": "P.10. Administration",
            "excerpt": "Lot number system- 1\n\nLot No. - SG-20-21001\nSG – Star Global\n20 - Crop Year\n21 - Calendar Year\n001 - Serial No."
          },
          {
            "lot numbering system": "Lot number system- 2\n\nLot No.EXP-24124\nExp- Export \n24- Initial two is the current year\n124- Serial / General Number",
            "reference": "P.10. Administration",
            "excerpt": "Lot number system- 2\n\nLot No.EXP-24124\nExp- Export \n24- Initial two is the current year\n124- Serial / General Number"
          },
          {
            "lot numbering system": "Lot number system- 3\n\nSLT/03/24/SONA/0100\nSLT- Buyer Name\n03- Is Month\n24- Year\nSona- Rice Variety \n0100- General Number",
            "reference": "P.10. Administration",
            "excerpt": "Lot number system- 3\n\nSLT/03/24/SONA/0100\nSLT- Buyer Name\n03- Is Month\n24- Year\nSona- Rice Variety \n0100- General Number"
          },
          {
            "lot numbering system": "Lot Number System-4\nSG-TFF 22 23 002\nSG- Star Global\nTFF- Buyer Name \n22- Crop Year \n23 -Process year\n002- General Number",
            "reference": "P.10. Administration",
            "excerpt": "Lot Number System-4\nSG-TFF 22 23 002\nSG- Star Global\nTFF- Buyer Name \n22- Crop Year \n23 -Process year\n002- General Number"
          }
        ]
      },
      {
        "TYPE": "LST",
        "DATA": [
          {
            "traceability flow": "Lot numbering system is followed to track down the product",
            "reference": "P.10. Administration",
            "excerpt": "Lot numbering system is followed to track down the product"
          },
          {
            "traceability flow": "Through lot numbering system to product is traced.",
            "reference": "FP.2. Supply chain / suppliers",
            "excerpt": "Through lot numbering system to product is traced."
          }
        ]
      },
      {
        "TYPE": "TXT",
        "DATA": [
          {
            "records used": "Records are also maintained for audit trail",
            "reference": "FP.2. Supply chain / suppliers",
            "excerpt": "Records are also maintained for audit trail"
          }
        ]
      }
    ]
  },
  {
    "CARD_NAME": "Transaction and Inventory Records",
    "SUMMERY": "Organic farm plot verified during field inspection. All buffer zones, storage areas, and harvest records meet certification standards with good lot tracking and clean equipment maintenance throughout.",
    "INDEX": 2,
    "STATUS": "Documented",
    "FORMAT": [
      {
        "TYPE": "LST",
        "DATA": [
          {
            "incoming record": "Inward record",
            "reference": "P.10. Administration",
            "excerpt": "Inward record"
          },
          {
            "incoming record": "Bill of lading",
            "reference": "P.10. Administration",
            "excerpt": "Bill of lading"
          },
          {
            "incoming record": "Inward TC",
            "reference": "P.10. Administration",
            "excerpt": "Inward TC"
          },
          {
            "incoming record": "Reception cheklist",
            "reference": "P.10. Administration",
            "excerpt": "Reception cheklist"
          },
          {
            "incoming record": "reception checklist",
            "reference": "FP.3. Critical ORGANIC control points",
            "excerpt": "reception checklist maintained."
          }
        ]
      },
      {
        "TYPE": "LST",
        "DATA": [
          {
            "processing record": "processing recored",
            "reference": "P.10. Administration",
            "excerpt": "processing recored"
          }
        ]
      },
      {
        "TYPE": "LST",
        "DATA": [
          {
            "inventory record": "Inward -outward record",
            "reference": "P.10. Administration",
            "excerpt": "Inward -outward record"
          },
          {
            "inventory record": "stock record",
            "reference": "P.10. Administration",
            "excerpt": "stock record."
          }
        ]
      },
      {
        "TYPE": "LST",
        "DATA": [
          {
            "outgoing record": "Outward record",
            "reference": "P.10. Administration",
            "excerpt": "Outward record."
          },
          {
            "outgoing record": "Bill of lading",
            "reference": "P.10. Administration",
            "excerpt": "Outward record. Bill of lading, Invoice,etc"
          },
          {
            "outgoing record": "Invoice",
            "reference": "P.10. Administration",
            "excerpt": "Invoice"
          },
          {
            "outgoing record": "Outward vehicle inspection checklist",
            "reference": "P.8. Facility pest management and cleaning, Organic Control Points",
            "excerpt": "Outward vehicle inspection checklist is maintained."
          }
        ]
      }
    ]
  },
  {
    "CARD_NAME": "Storage, Identification and Mass Balance",
    "SUMMERY": "Organic farm plot verified during field inspection. All buffer zones, storage areas, and harvest records meet certification standards with good lot tracking and clean equipment maintenance throughout.",
    "INDEX": 3,
    "STATUS": "Documented",
    "FORMAT": [
      {
        "TYPE": "TBL",
        "DATA": [
          {
            "storage": "Unfinished and Final Product Storage Space",
            "stored product": "Raw products & Final products (based on requiremnet and avilabilty)",
            "unit": "stacks, pallets",
            "capacity": "600 MT",
            "dedicated organic": "true",
            "reference": "P.4. Facilities and activities in the unit",
            "excerpt": "600 MT"
          },
          {
            "storage": "Unfinished and Final Product Storage Space",
            "stored product": "Raw products & Final products (based on requiremnet and avilabilty)",
            "unit": "stacks, pallets",
            "capacity": "200 MT",
            "dedicated organic": "true",
            "reference": "P.4. Facilities and activities in the unit",
            "excerpt": "200 MT"
          },
          {
            "storage": "cold Storage  (Chamber-1, Chanber-2, Chnaber-3)",
            "stored product": "Final product and Raw Product",
            "unit": "stacks, pallets",
            "capacity": "160 MT, 160 MT 80 MT",
            "dedicated organic": "true",
            "reference": "P.4. Facilities and activities in the unit",
            "excerpt": "cold Storage  (Chamber-1, Chanber-2, Chnaber-3)"
          },
          {
            "storage": "Anti Room",
            "stored product": "Final product and Raw Product",
            "unit": "stacks, pallets",
            "capacity": "400 MT",
            "dedicated organic": "true",
            "reference": "P.4. Facilities and activities in the unit",
            "excerpt": "Anti Room"
          }
        ]
      },
      {
        "TYPE": "LST",
        "DATA": [
          {
            "storage and segregation": "Unit is dedicated to organic. Storage is done in cleaned area where prohibited substance are not used.",
            "reference": "P.8. Facility pest management and cleaning, Organic Control Points",
            "excerpt": "Unit is dedicated to organic. Storage is done in cleaned area where prohibited substance are not used."
          },
          {
            "storage and segregation": "The Star Global unit occupies entire dedicated buiding with closed premises, and there is no open area, thereby preventing any risk of contamination.",
            "reference": "P.8. Facility pest management and cleaning, Organic Control Points",
            "excerpt": "The Star Global unit occupies entire dedicated buiding with closed premises, and there is no open area, thereby preventing any risk of contamination."
          },
          {
            "identification": "The products are labeled with the organic label throughout the process to avoid contamination.",
            "reference": "P.8. Facility pest management and cleaning, Organic Control Points",
            "excerpt": "The products are labeled with the organic label throughout the process to avoid contamination."
          },
          {
            "storage materials": "no reuse of bins and packing material are used , we have seprate unit for repacking.  Pallets racks used are reused but cleaned with dry brooming or vaccum cleaner before use.",
            "reference": "P.8. Facility pest management and cleaning, Organic Control Points",
            "excerpt": "no reuse of bins and packing material are used , we have seprate unit for repacking.  Pallets racks used are reused but cleaned with dry brooming or vaccum cleaner before use."
          }
        ]
      },
      {
        "TYPE": "TXT",
        "DATA": [
          {
            "mass balance": "inward outward and processing recored",
            "reference": "P.10. Administration",
            "excerpt": "inward outward and processing recored"
          }
        ]
      },
      {
        "TYPE": "LST",
        "DATA": [
          {
            "mass balance record": "inward",
            "reference": "P.10. Administration",
            "excerpt": "inward"
          },
          {
            "mass balance record": "outward",
            "reference": "P.10. Administration",
            "excerpt": "outward"
          },
          {
            "mass balance record": "processing recored",
            "reference": "P.10. Administration",
            "excerpt": "processing recored"
          }
        ]
      }
    ]
  },
  {
    "CARD_NAME": "Recordkeeping Effectiveness",
    "SUMMERY": "Organic farm plot verified during field inspection. All buffer zones, storage areas, and harvest records meet certification standards with good lot tracking and clean equipment maintenance throughout.",
    "INDEX": 4,
    "STATUS": "Partial",
    "FORMAT": [
      {
        "TYPE": "TBL",
        "DATA": [
          {
            "part": "Procedure",
            "OSP response": "Regular monitoring of recordkeeping system is done by processing in charge.",
            "reference": "P.10. Administration",
            "excerpt": "Regular monitoring of recordkeeping system is done by processing in charge."
          },
          {
            "part": "Responsible Person",
            "OSP response": "processing in charge",
            "reference": "P.10. Administration",
            "excerpt": "processing in charge"
          },
          {
            "part": "Frequency",
            "OSP response": "Regular monitoring",
            "reference": "P.10. Administration",
            "excerpt": "Regular monitoring"
          },
          {
            "part": "Method of Records",
            "OSP response": "Not stated in OSP",
            "reference": "",
            "excerpt": ""
          }
        ]
      }
    ]
  },
  {
    "CARD_NAME": "Supporting Compliance Documents",
    "SUMMERY": "Organic farm plot verified during field inspection. All buffer zones, storage areas, and harvest records meet certification standards with good lot tracking and clean equipment maintenance throughout.",
    "INDEX": 5,
    "STATUS": "Documented",
    "FORMAT": [
      {
        "TYPE": "LST",
        "DATA": [
          {
            "supporting document": "facilities map",
            "reference": "P.4. Facilities and activities in the unit",
            "excerpt": "Is a facilities map attached?"
          },
          {
            "supporting document": "storage map",
            "reference": "P.4. Facilities and activities in the unit",
            "excerpt": "Is a storage map attached?"
          },
          {
            "supporting document": "Cleaning Sop",
            "reference": "P.8. Facility pest management and cleaning, Organic Control Points",
            "excerpt": "As per above (Cleaning Sop attached )"
          },
          {
            "supporting document": "Approved Product Spec and Label",
            "reference": "P.5. Products and labels",
            "excerpt": "Approved Product Spec and Label is attached and listed in Declaration"
          },
          {
            "supporting document": "Valid  certificates",
            "reference": "P.5. Products and labels",
            "excerpt": "We willl check the Valid  certificates for all the products applied under the US-Canada equivalence arrangement."
          },
          {
            "supporting document": "vaild scope certificate",
            "reference": "P.7. Ingredients, additives, processing aids",
            "excerpt": "via vaild scope certificate"
          }
        ]
      }
    ]
  },
  {
    "CARD_NAME": "Points of Attention",
    "SUMMERY": "Organic farm plot verified during field inspection. All buffer zones, storage areas, and harvest records meet certification standards with good lot tracking and clean equipment maintenance throughout.",
    "INDEX": 6,
    "STATUS": "Documented",
    "FORMAT": [
      {
        "TYPE": "LST",
        "DATA": [
          {
            "headline": "Receiving of organic rice (Unit is locatied at shivakriti primises and organic plant is dedicataed but not hole unit, commen gate entrace for both material )",
            "reference": "P.4. Facilities and activities in the unit",
            "excerpt": "Receiving of organic rice (Unit is locatied at shivakriti primises and organic plant is dedicataed but not hole unit, commen gate entrace for both material )"
          },
          {
            "headline": "This year the Unfinished and finished products are stored together with increase in storage capacity of 200 MT.",
            "reference": "1.5. Summary statement (FOR RENEWAL APPLICANTS ONLY)",
            "excerpt": "This year the Unfinished and finished products are stored together with increase in storage capacity of 200 MT."
          },
          {
            "headline": "Non-conformities detected in last inspection of other CB(s): Yes",
            "reference": "1.4. Other certificates",
            "excerpt": "Yes"
          }
        ]
      }
    ]
  }
]
''';
}
