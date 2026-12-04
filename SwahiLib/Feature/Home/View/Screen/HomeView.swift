//
//  HomeView.swift
//  SwahiLib
//
//  Created by @sirodevs on 30/04/2025.
//

import SwiftUI

struct HomeView: View {
    @StateObject private var viewModel: HomeViewModel = {
        DiContainer.shared.resolve(HomeViewModel.self)
    }()
    
    @StateObject private var libraryViewModel: LibraryViewModel = {
        DiContainer.shared.resolve(LibraryViewModel.self)
    }()
    
    var body: some View {
        stateContent
        .edgesIgnoringSafeArea(.bottom)
        .task { viewModel.fetchData() }
        .task {
            await MainActor.run {
                DiContainer.shared.resolve(GameViewModelFactory.self).makeGamesHub().onAppOpen()
            }
        }
        .fullScreenCover(item: $viewModel.homeDestination) { destination in
            NavigationStack {
                switch destination {
                case .dailyWord:
                    DailyWordScreen()
                case .dailyProverb:
                    DailyProverbScreen()
                case .settings:
                    SettingsView(viewModel: viewModel)
                }
            }
        }
    }
    
    @ViewBuilder
    private var stateContent: some View {
        switch viewModel.uiState {
            case .loading:
                HomeSkeleton()
                
            case .filtered:
                ZStack(alignment: .leading) {
                    TabView {
                        HomeSearch(viewModel: viewModel)
                            .tabItem {
                                Label("Tafuta", systemImage: "magnifyingglass")
                            }
                        
                        LibraryView(viewModel: libraryViewModel, homeViewModel: viewModel)
                            .tabItem {
                                Label("Maktaba", systemImage: "books.vertical.fill")
                            }
                        
                        EngageView(homeViewModel: viewModel)
                            .tabItem {
                                Label(localized("games.tab.title"), systemImage: "gamecontroller.fill")
                            }
                    }
                    .environment(\.horizontalSizeClass, .compact)

                    NavDrawer(isOpen: $viewModel.isDrawerOpen) { destination in
                        viewModel.homeDestination = destination
                    }
                }
                
            case .error(let msg):
                ErrorState(message: msg) {
                    Task { viewModel.fetchData() }
                }
                
            default:
                HomeSkeleton()
        }
    }
}
