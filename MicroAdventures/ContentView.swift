//
//  ContentView.swift
//  MicroAdventures
//
//  Created by Jaya Singh on 8/31/26.
//

import MapKit
import SwiftUI

enum AdventureCategory: String, CaseIterable, Identifiable {
    case nature = "Nature"
    case food = "Food"
    case culture = "Culture"
    case wellness = "Wellness"

    var id: Self { self }
}

enum EffortLevel: String, CaseIterable, Identifiable {
    case easy = "Easy"
    case moderate = "Moderate"
    case challenging = "Challenging"

    var id: Self { self }
}

struct Adventure: Identifiable {
    let id = UUID()
    let title: String
    let description: String
    let category: AdventureCategory
    let effortLevel: EffortLevel
    let locationName: String
    let latitude: Double
    let longitude: Double
    var isCompleted: Bool

    var coordinate: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }
}

struct ContentView: View {
    @State private var adventures = Adventure.sampleData
    @State private var currentAdventureID = Adventure.sampleData[0].id
    @State private var selectedCategories = Set(AdventureCategory.allCases)
    @State private var selectedEffortLevels = Set(EffortLevel.allCases)

    @State private var cameraPosition: MapCameraPosition = .region(
        MKCoordinateRegion(
            center: Adventure.sampleData[0].coordinate,
            span: MKCoordinateSpan(latitudeDelta: 0.03, longitudeDelta: 0.03)
        )
    )

    var body: some View {
        NavigationStack {
            ZStack {
                Map(position: $cameraPosition) {
                    ForEach(filteredAdventures) { adventure in
                        Marker(adventure.title, coordinate: adventure.coordinate)
                    }
                }
                .ignoresSafeArea(edges: .bottom)

                if let currentAdventure {
                    adventureInfoCard(for: currentAdventure)
                        .padding(.horizontal)
                        .padding(.top, 12)
                        .frame(maxHeight: .infinity, alignment: .top)
                }

                nextAdventureButton
                    .padding(.horizontal)
                    .padding(.bottom, 28)
                    .frame(maxHeight: .infinity, alignment: .bottom)
            }
            .navigationTitle("Micro Adventures")
            .navigationBarTitleDisplayMode(.large)
            .onChange(of: selectedCategories) {
                updateCurrentAdventureForFilters()
            }
            .onChange(of: selectedEffortLevels) {
                updateCurrentAdventureForFilters()
            }
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Menu {
                        Section("Categories") {
                            Button("Select All") {
                                selectedCategories = Set(AdventureCategory.allCases)
                            }

                            ForEach(AdventureCategory.allCases) { category in
                                Toggle(
                                    category.rawValue,
                                    isOn: categoryBinding(for: category)
                                )
                            }
                        }

                        Section("Effort") {
                            Button("Select All") {
                                selectedEffortLevels = Set(EffortLevel.allCases)
                            }

                            ForEach(EffortLevel.allCases) { effortLevel in
                                Toggle(
                                    effortLevel.rawValue,
                                    isOn: effortLevelBinding(for: effortLevel)
                                )
                            }
                        }
                    } label: {
                        Label("Filters", systemImage: "line.3.horizontal.decrease.circle")
                    }
                }
            }
        }
    }

    private var filteredAdventures: [Adventure] {
        adventures.filter { adventure in
            selectedCategories.contains(adventure.category)
            && selectedEffortLevels.contains(adventure.effortLevel)
        }
    }

    private var currentAdventure: Adventure? {
        if let adventure = adventures.first(where: { $0.id == currentAdventureID }),
           filteredAdventures.contains(where: { $0.id == adventure.id }) {
            return adventure
        }

        return filteredAdventures.first
    }

    private var nextAdventureButton: some View {
        Button {
            showNextAdventure()
        } label: {
            Label("Next Adventure", systemImage: "arrow.right.circle.fill")
                .font(.headline)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
        }
        .buttonStyle(.borderedProminent)
        .controlSize(.large)
        .shadow(radius: 8, y: 4)
        .disabled(filteredAdventures.isEmpty)
    }

    private func adventureInfoCard(for adventure: Adventure) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 8) {
                pill(adventure.category.rawValue, color: .green)
                pill(adventure.effortLevel.rawValue, color: .blue)
                Spacer()
            }

            Text(adventure.title)
                .font(.headline)
                .fontWeight(.bold)

            Text(adventure.description)
                .font(.subheadline)
                .foregroundStyle(.secondary)

            Label(adventure.locationName, systemImage: "mappin.and.ellipse")
                .font(.caption)
                .foregroundStyle(.secondary)

            HStack {
                Spacer()

                Button {
                    toggleCompletion(for: adventure)
                } label: {
                    Label(
                        adventure.isCompleted ? "Complete" : "Not Complete",
                        systemImage: adventure.isCompleted ? "checkmark.circle.fill" : "circle"
                    )
                }
                .buttonStyle(.borderedProminent)
            }
        }
        .padding()
        .background(.regularMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .shadow(radius: 8, y: 4)
    }

    private func pill(_ title: String, color: Color) -> some View {
        Text(title)
            .font(.caption)
            .fontWeight(.semibold)
            .foregroundStyle(color)
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .background(color.opacity(0.12))
            .clipShape(Capsule())
    }

    private func toggleCompletion(for adventure: Adventure) {
        guard let index = adventures.firstIndex(where: { $0.id == adventure.id }) else {
            return
        }

        adventures[index].isCompleted.toggle()
    }

    private func showNextAdventure() {
        guard !filteredAdventures.isEmpty else {
            return
        }

        let nextAdventure: Adventure

        if let currentIndex = filteredAdventures.firstIndex(where: { $0.id == currentAdventureID }) {
            let nextIndex = filteredAdventures.index(after: currentIndex)
            nextAdventure = filteredAdventures[nextIndex == filteredAdventures.endIndex ? filteredAdventures.startIndex : nextIndex]
        } else {
            nextAdventure = filteredAdventures[0]
        }

        currentAdventureID = nextAdventure.id
        cameraPosition = .region(
            MKCoordinateRegion(
                center: nextAdventure.coordinate,
                span: MKCoordinateSpan(latitudeDelta: 0.03, longitudeDelta: 0.03)
            )
        )
    }

    private func updateCurrentAdventureForFilters() {
        guard let currentAdventure else {
            return
        }

        currentAdventureID = currentAdventure.id
        cameraPosition = .region(
            MKCoordinateRegion(
                center: currentAdventure.coordinate,
                span: MKCoordinateSpan(latitudeDelta: 0.03, longitudeDelta: 0.03)
            )
        )
    }

    private func categoryBinding(for category: AdventureCategory) -> Binding<Bool> {
        Binding {
            selectedCategories.contains(category)
        } set: { isSelected in
            if isSelected {
                selectedCategories.insert(category)
            } else {
                selectedCategories.remove(category)
            }
        }
    }

    private func effortLevelBinding(for effortLevel: EffortLevel) -> Binding<Bool> {
        Binding {
            selectedEffortLevels.contains(effortLevel)
        } set: { isSelected in
            if isSelected {
                selectedEffortLevels.insert(effortLevel)
            } else {
                selectedEffortLevels.remove(effortLevel)
            }
        }
    }
}

extension Adventure {
    static let sampleData = [
        Adventure(
            title: "Neighborhood Sunrise Walk",
            description: "Take a quiet loop through nearby streets or trails before the day gets busy.",
            category: .nature,
            effortLevel: .easy,
            locationName: "Apple Park Visitor Center",
            latitude: 37.3328,
            longitude: -122.0054,
            isCompleted: false
        ),
        Adventure(
            title: "Tiny Picnic Reset",
            description: "Pack one snack, find a patch of grass, and spend twenty minutes outside.",
            category: .wellness,
            effortLevel: .easy,
            locationName: "Cupertino Memorial Park",
            latitude: 37.3230,
            longitude: -122.0446,
            isCompleted: false
        ),
        Adventure(
            title: "New-to-You Bakery Stop",
            description: "Pick a nearby bakery or cafe you have never tried and order one small treat.",
            category: .food,
            effortLevel: .easy,
            locationName: "Downtown Cupertino",
            latitude: 37.3229,
            longitude: -122.0322,
            isCompleted: true
        ),
        Adventure(
            title: "Pocket Sketch Walk",
            description: "Visit a public art spot and sketch one interesting detail in your notes app.",
            category: .culture,
            effortLevel: .moderate,
            locationName: "Triton Museum of Art",
            latitude: 37.3525,
            longitude: -121.9676,
            isCompleted: false
        ),
        Adventure(
            title: "Creek Trail Mini Trek",
            description: "Follow the creek path until you notice three sounds you would normally miss.",
            category: .nature,
            effortLevel: .moderate,
            locationName: "Stevens Creek Trail",
            latitude: 37.3985,
            longitude: -122.0792,
            isCompleted: false
        ),
        Adventure(
            title: "Hilltop Golden Hour",
            description: "Climb to a viewpoint near sunset and take one photo facing away from the sun.",
            category: .nature,
            effortLevel: .challenging,
            locationName: "Rancho San Antonio Preserve",
            latitude: 37.3323,
            longitude: -122.0865,
            isCompleted: false
        )
    ]
}

#Preview {
    ContentView()
}
