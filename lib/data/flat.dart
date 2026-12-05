/// True when an averaged accelerometer reading (m/s²) looks like a phone lying
/// flat with the screen up: gravity on Z, almost nothing on X and Y.
bool isLyingFlat(double x, double y, double z) =>
    x.abs() < 2.5 && y.abs() < 2.5 && z > 8;
