import Foundation

struct OtherApp: Identifiable {
    let id = UUID()
    let name: String
    let description: String
    let iconName: String
    let appStoreId: String
}

let otherApps = [
    OtherApp(
        name: "Facelook: Face Swap AI Photo",
        description: "Face Swapper & Deepfake Reface",
        iconName: "FacelookIcon",
        appStoreId: "6739427948"
    ),
    OtherApp(
        name: "Hairlab: AI Hair Change Editor",
        description: "AI Hair & Color Cut Tools",
        iconName: "HairlabIcon",
        appStoreId: "6739703508"
    ),
    OtherApp(
        name: "Future Baby Generate AI",
        description: "What My Baby look Like",
        iconName: "BabyIcon",
        appStoreId: "6743156437"
    )
]
