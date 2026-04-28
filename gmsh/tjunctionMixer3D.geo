SetFactory("OpenCASCADE");

DefineConstant[
    lcBase = {0.007, Name "Mesh/lcBase"},
    lcJunction = {0.0025, Name "Mesh/lcJunction"},
    Lin = {0.08, Name "Geometry/Lin"},
    Lout = {0.18, Name "Geometry/Lout"},
    D = {0.02, Name "Geometry/D"},
    W = {0.02, Name "Geometry/W"}
];

Point(1) = {-Lin, -D/2, 0, lcBase};
Point(2) = { Lin, -D/2, 0, lcBase};
Point(3) = { Lin,  D/2, 0, lcBase};
Point(4) = { D/2,  D/2, 0, lcJunction};
Point(5) = { D/2,  Lout, 0, lcBase};
Point(6) = {-D/2,  Lout, 0, lcBase};
Point(7) = {-D/2,  D/2, 0, lcJunction};
Point(8) = {-Lin,  D/2, 0, lcBase};

Line(1) = {1, 2};
Line(2) = {2, 3};
Line(3) = {3, 4};
Line(4) = {4, 5};
Line(5) = {5, 6};
Line(6) = {6, 7};
Line(7) = {7, 8};
Line(8) = {8, 1};

Curve Loop(1) = {1, 2, 3, 4, 5, 6, 7, 8};
Plane Surface(1) = {1};

Field[1] = Distance;
Field[1].PointsList = {4, 7};

Field[2] = Threshold;
Field[2].IField = 1;
Field[2].LcMin = lcJunction;
Field[2].LcMax = lcBase;
Field[2].DistMin = D/3;
Field[2].DistMax = 3*D;

Background Field = 2;

Mesh.Algorithm = 6;
Mesh.Algorithm3D = 1;
Mesh.Optimize = 1;
Mesh.OptimizeNetgen = 1;

extrudeResult[] = Extrude {0, 0, W}
{
    Surface{1};
};

Physical Surface("walls") =
{
    1,
    extrudeResult[0],
    extrudeResult[2],
    extrudeResult[4],
    extrudeResult[5],
    extrudeResult[7],
    extrudeResult[8]
};

Physical Surface("inletB") = {extrudeResult[3]};
Physical Surface("outlet") = {extrudeResult[6]};
Physical Surface("inletA") = {extrudeResult[9]};
Physical Volume("fluid") = {extrudeResult[1]};
