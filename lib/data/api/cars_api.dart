import '../models/car.dart';

abstract class CarsApi {
  Future<List<Car>> getCarsByDriver(String driverId);

  Future<Car> createCar({
    required String driverId,
    required String model,
    required String number,
    required String color,
  });
}
