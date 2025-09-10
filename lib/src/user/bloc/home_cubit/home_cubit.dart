import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:location/location.dart';
import 'package:logger/logger.dart';
import 'package:maydon_go/src/common/service/api/api_client.dart';
import 'package:maydon_go/src/common/service/api/stadium_service.dart';
import '../../../common/model/stadium_model.dart';
import '../../../common/router/app_routes.dart';
import '../../../common/service/location_service.dart';
import '../../../common/service/marker_service.dart';
import 'home_state.dart';

class HomeCubit extends Cubit<HomeState> {
  final LocationService _locationService;
  final MarkerService _markerService;
  final Logger _logger = Logger();

  int _selectedIndex = 0;
  LocationData? _currentLocation;
  Set<Marker> _markers = {};
  GoogleMapController? _mapController;
  List<StadiumDetail> _stadiums = [];
  List<StadiumDetail> _searchResults = [];
  Timer? _debounce;

  // Faqat kerak bo'lganda StreamController'larni yaratamiz
  final StreamController<List<StadiumDetail>> _stadiumStreamController =
  StreamController.broadcast();
  final StreamController<Set<Marker>> _markerStreamController =
  StreamController.broadcast();
  final StreamController<LocationData?> _locationStreamController =
  StreamController.broadcast();
  final StreamController<List<StadiumDetail>> _searchStreamController =
  StreamController.broadcast();

  HomeCubit({
    required LocationService locationService,
    required MarkerService markerService,
  })  : _locationService = locationService,
        _markerService = markerService,
        super(HomeInitialState()) {
    _initializeData();
  }

  int get selectedIndex => _selectedIndex;
  List<StadiumDetail> get stadiums => _stadiums;
  Set<Marker> get markers => _markers;
  LocationData? get currentLocation => _currentLocation;
  List<StadiumDetail> get searchResults => _searchResults;

  Stream<List<StadiumDetail>> get stadiumStream => _stadiumStreamController.stream;
  Stream<Set<Marker>> get markerStream => _markerStreamController.stream;
  Stream<LocationData?> get locationStream => _locationStreamController.stream;
  Stream<List<StadiumDetail>> get searchStream => _searchStreamController.stream;

  Future<void> _initializeData() async {
    try {
      emit(HomeLoadingState());

      // Parallel ravishda location va stadiumlarni yuklaymiz
      await Future.wait([
        _fetchLocation(),
        _fetchStadiums(),
      ]);

      await _setMarkers();

      emit(HomeLoadedState(
        stadiums: _stadiums,
        markers: _markers,
        currentLocation: _currentLocation,
        searchResults: _searchResults,
      ));
    } catch (e) {
      _logger.e('Initialization error: $e');
      emit(HomeErrorState(error: e.toString()));
    }
  }

  Future<void> _fetchStadiums() async {
    try {
      _stadiums = await StadiumService(ApiClient().dio).getAllStadiums();
      _stadiumStreamController.add(_stadiums);
      _searchStreamController.add(_stadiums);
    } catch (e) {
      _logger.e('Fetch stadiums error: $e');
      rethrow;
    }
  }

  Future<void> _fetchLocation() async {
    try {
      _currentLocation = await _locationService.getCurrentLocation();
      if (_currentLocation != null) {
        _locationStreamController.add(_currentLocation);
      }
    } catch (e) {
      _logger.e('Fetch location error: $e');
      rethrow;
    }
  }

  void goToCurrentLocation() {
    if (_currentLocation != null && _mapController != null) {
      _mapController!.animateCamera(
        CameraUpdate.newCameraPosition(
          CameraPosition(
            target: LatLng(
              _currentLocation!.latitude!,
              _currentLocation!.longitude!,
            ),
            zoom: 15,
          ),
        ),
      );
    }
  }

  void onMapCreated(GoogleMapController? controller) {
    _mapController = controller;
    emit(HomeLoadedState(
      stadiums: _stadiums,
      markers: _markers,
      currentLocation: _currentLocation,
      searchResults: _searchResults,
    ));
  }

  void onMarkerTap(int stadiumId, BuildContext context) {
    context.pushNamed(AppRoutes.detailStadium, extra: stadiumId);
  }

  Future<void> _setMarkers() async {
    if (_stadiums.isEmpty || _currentLocation == null) return;

    try {
      _markers = await _markerService.setMarkers(
        LatLng(_currentLocation!.latitude!, _currentLocation!.longitude!),
        _stadiums,
      );
      _markerStreamController.add(_markers);
    } catch (e) {
      _logger.e('Set markers error: $e');
    }
  }

  void updateIndex(int index) {
    if (_selectedIndex != index) {
      _selectedIndex = index;
      emit(HomeLoadedState(
        stadiums: _stadiums,
        markers: _markers,
        currentLocation: _currentLocation,
        searchResults: _searchResults,
      ));
    }
  }

  void moveCamera(LatLng target, {int? stadiumId, BuildContext? context}) {
    if (_mapController != null) {
      _mapController!.animateCamera(
        CameraUpdate.newCameraPosition(
          CameraPosition(
            target: target,
            zoom: 16,
          ),
        ),
      );
    }

    if (stadiumId != null && context != null) {
      onMarkerTap(stadiumId, context);
    }

    emit(HomeLoadedState(
      stadiums: _stadiums,
      markers: _markers,
      currentLocation: _currentLocation,
      searchResults: _searchResults,
    ));
  }

  void searchStadiums(String query) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();

    _debounce = Timer(const Duration(milliseconds: 300), () {
      if (query.isEmpty) {
        _searchResults = List.from(_stadiums);
      } else {
        final queryLower = query.toLowerCase();
        _searchResults = _stadiums
            .where((stadium) => stadium.name?.toLowerCase().contains(queryLower) ?? false)
            .toList()
          ..sort((a, b) => (a.name ?? '').compareTo(b.name ?? ''));
      }

      _searchStreamController.add(_searchResults);
      emit(HomeLoadedState(
        stadiums: _stadiums,
        markers: _markers,
        currentLocation: _currentLocation,
        searchResults: _searchResults,
      ));
    });
  }

  void clearSearchResults() {
    _searchResults.clear();
    _searchStreamController.add(_searchResults);
    emit(HomeLoadedState(
      stadiums: _stadiums,
      markers: _markers,
      currentLocation: _currentLocation,
      searchResults: _searchResults,
    ));
  }

  // Yangilash metodini qo'shamiz (pull-to-refresh yoki boshqa triggerlar uchun)
  Future<void> refreshData() async {
    try {
      emit(HomeLoadingState());
      await Future.wait([
        _fetchLocation(),
        _fetchStadiums(),
      ]);
      await _setMarkers();

      emit(HomeLoadedState(
        stadiums: _stadiums,
        markers: _markers,
        currentLocation: _currentLocation,
        searchResults: _searchResults,
      ));
    } catch (e) {
      _logger.e('Refresh error: $e');
      emit(HomeErrorState(error: e.toString()));
    }
  }

  @override
  Future<void> close() {
    _mapController?.dispose();
    _debounce?.cancel();

    // Faqat ochiq bo'lsa yopamiz
    if (!_stadiumStreamController.isClosed) _stadiumStreamController.close();
    if (!_markerStreamController.isClosed) _markerStreamController.close();
    if (!_locationStreamController.isClosed) _locationStreamController.close();
    if (!_searchStreamController.isClosed) _searchStreamController.close();

    return super.close();
  }
}