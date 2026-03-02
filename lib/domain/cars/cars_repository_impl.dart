import '../../data/api/cars_api.dart';
import '../../data/models/car.dart';
import 'cars_repository.dart';

class CarsRepositoryImpl implements CarsRepository {
  CarsRepositoryImpl(this._api);

  final CarsApi _api;

  @override
  Future<List<Car>> getCarsByDriver(String driverId) => _api.getCarsByDriver(driverId);

  @override
  Future<Car> createCar({
    required String driverId,
    required String model,
    required String number,
    required String color,
  }) =>
      _api.createCar(driverId: driverId, model: model, number: number, color: color);
}
