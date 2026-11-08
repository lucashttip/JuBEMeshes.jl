"""
    make_square(l=2.0, z1=0.0, z2=0.0, nf=10)

Helper to construct a flat or inclined quadrilateral surface in Gmsh.
"""
function make_square(l=2.0, z1=0.0, z2=0.0, nf=10)
    points = [
        1   -l/2.0  -l/2.0  z1
        2   l/2.0   -l/2.0  z2
        3   l/2.0   l/2.0   z2
        4   -l/2.0  l/2.0   z1
    ]

    lines = [
        1 1 2
        2 2 3
        3 3 4
        4 4 1
    ]

    curves = [
        1 -4 -3 -2 -1
    ]
        
    surfaces = [1]
    
    ps, ls, cs, ss = create_points_curves_surfs(points, lines, curves, surfaces)

    make_lines_transfinite(ls, nf + 1)
    set_squares(ss)

    return ss[1]
end

"""
    make_soil_foundation_layer_traps(a=1.0, fl=2.0, fs=10.0, z=0.0, nf=18, ns=9, inverse=false)

Constructs the geometry and transfinite mesh for a foundation footprint and 4 surrounding soil trapezoids at elevation `z`.
"""
function make_soil_foundation_layer_traps(a=1.0, fl=2.0, fs=10.0, z=0.0, nf=18, ns=9, inverse=false)
    p1 = gmsh.model.geo.addPoint(-fl*a/2.0, -fl*a/2.0, z)
    p2 = gmsh.model.geo.addPoint(fl*a/2.0, -fl*a/2.0, z)
    p3 = gmsh.model.geo.addPoint(fl*a/2.0, fl*a/2.0, z)
    p4 = gmsh.model.geo.addPoint(-fl*a/2.0, fl*a/2.0, z)
    
    l1 = gmsh.model.geo.addLine(p1, p2)
    l2 = gmsh.model.geo.addLine(p2, p3)
    l3 = gmsh.model.geo.addLine(p3, p4)
    l4 = gmsh.model.geo.addLine(p4, p1)
    
    if !inverse
        c1 = gmsh.model.geo.addCurveLoop([l1, l2, l3, l4])
    else
        c1 = gmsh.model.geo.addCurveLoop([-l4, -l3, -l2, -l1])
    end
    
    s1 = gmsh.model.geo.addPlaneSurface([c1])
    
    p5 = gmsh.model.geo.addPoint(-fs*a/2.0, -fs*a/2.0, z)
    p6 = gmsh.model.geo.addPoint(fs*a/2.0, -fs*a/2.0, z)
    p7 = gmsh.model.geo.addPoint(fs*a/2.0, fs*a/2.0, z)
    p8 = gmsh.model.geo.addPoint(-fs*a/2.0, fs*a/2.0, z)
    
    l5 = gmsh.model.geo.addLine(p5, p6)
    l6 = gmsh.model.geo.addLine(p6, p7)
    l7 = gmsh.model.geo.addLine(p7, p8)
    l8 = gmsh.model.geo.addLine(p8, p5)
    
    l9 = gmsh.model.geo.addLine(p1, p5)
    l10 = gmsh.model.geo.addLine(p2, p6)
    l11 = gmsh.model.geo.addLine(p3, p7)
    l12 = gmsh.model.geo.addLine(p4, p8)
    
    if !inverse
        c2 = gmsh.model.geo.addCurveLoop([l5, -l10, -l1, l9])
        c3 = gmsh.model.geo.addCurveLoop([l6, -l11, -l2, l10])
        c4 = gmsh.model.geo.addCurveLoop([l7, -l12, -l3, l11])
        c5 = gmsh.model.geo.addCurveLoop([l8, -l9, -l4, l12])
    else
        c2 = gmsh.model.geo.addCurveLoop([-l9, l1, l10, -l5])
        c3 = gmsh.model.geo.addCurveLoop([-l10, l2, l11, -l6])
        c4 = gmsh.model.geo.addCurveLoop([-l11, l3, l12, -l7])
        c5 = gmsh.model.geo.addCurveLoop([-l12, l4, l9, -l8])
    end
    
    s2 = gmsh.model.geo.addPlaneSurface([c2])
    s3 = gmsh.model.geo.addPlaneSurface([c3])
    s4 = gmsh.model.geo.addPlaneSurface([c4])
    s5 = gmsh.model.geo.addPlaneSurface([c5])
    
    gmsh.model.geo.mesh.setTransfiniteCurve(l1, nf + 1)
    gmsh.model.geo.mesh.setTransfiniteCurve(l2, nf + 1)
    gmsh.model.geo.mesh.setTransfiniteCurve(l3, nf + 1)
    gmsh.model.geo.mesh.setTransfiniteCurve(l4, nf + 1)
    gmsh.model.geo.mesh.setTransfiniteCurve(l5, nf + 1)
    gmsh.model.geo.mesh.setTransfiniteCurve(l6, nf + 1)
    gmsh.model.geo.mesh.setTransfiniteCurve(l7, nf + 1)
    gmsh.model.geo.mesh.setTransfiniteCurve(l8, nf + 1)
    gmsh.model.geo.mesh.setTransfiniteCurve(l9, ns + 1)
    gmsh.model.geo.mesh.setTransfiniteCurve(l10, ns + 1)
    gmsh.model.geo.mesh.setTransfiniteCurve(l11, ns + 1)
    gmsh.model.geo.mesh.setTransfiniteCurve(l12, ns + 1)
    
    gmsh.model.geo.mesh.setTransfiniteSurface(s1)
    gmsh.model.geo.mesh.setTransfiniteSurface(s2)
    gmsh.model.geo.mesh.setTransfiniteSurface(s3)
    gmsh.model.geo.mesh.setTransfiniteSurface(s4)
    gmsh.model.geo.mesh.setTransfiniteSurface(s5)
    
    gmsh.model.geo.mesh.setRecombine(2, s1)
    gmsh.model.geo.mesh.setRecombine(2, s2)
    gmsh.model.geo.mesh.setRecombine(2, s3)
    gmsh.model.geo.mesh.setRecombine(2, s4)
    gmsh.model.geo.mesh.setRecombine(2, s5)
    
    return s1, s2, s3, s4, s5
end

"""
    mesh_soil_surface(filename=""; a=1.0, fl=2.0, fs=10.0, nf=18, ns=9, popup=false)

Generates a 2D mesh of a central square foundation surrounded by 4 soil trapezoids on the ground surface.

# Arguments
- `filename::String`: Optional output filename base.
- `a::Number`: Characteristic foundation unit length (m).
- `fl::Number`: Foundation side length factor (`side = fl * a`).
- `fs::Number`: Outer soil domain side length factor (`side = fs * a`).
- `nf::Integer`: Number of element divisions along foundation edges.
- `ns::Integer`: Number of element divisions along radial soil edges.
- `popup::Bool`: If `true`, opens the Gmsh interactive viewer.

# Returns
- `String`: Filepath to the generated `.msh` file.
"""
function mesh_soil_surface(filename=""; a=1.0, fl=2.0, fs=10.0, nf=18, ns=9, popup=false)
    gmsh.initialize()
    try
        gmsh.model.add("SoilFoundation")
        
        s1, s2, s3, s4, s5 = make_soil_foundation_layer_traps(a, fl, fs, 0.0, nf, ns)
        gmsh.model.geo.synchronize()
        
        pf = gmsh.model.addPhysicalGroup(2, [s1])
        gmsh.model.setPhysicalName(2, pf, "Foundation")
        ps = gmsh.model.addPhysicalGroup(2, [s2, s3, s4, s5])
        gmsh.model.setPhysicalName(2, ps, "SoilSurface")
        
        gmsh.model.mesh.generate(2)
        
        name = filename != "" ? filename : "SoilFoundation_a=$(a)_fl=$(fl)_fs=$(fs)_nf=$(nf)"
        filename_msh = string(name, ".msh")
        filename_vtk = string(name, ".vtk")
        
        gmsh.write(filename_msh)
        gmsh.write(filename_vtk)
        
        if popup
            gmsh.fltk.run()
        end
        
        return filename_msh
    finally
        gmsh.finalize()
    end
end

"""
    mesh_ssi_double_layer(filename=""; a=1.0, fl=2.0, fs=10.0, nf=4, h=5.0, popup=false, nee=2, elementOrder=1)

Generates a structured boundary element mesh for a two-layer Soil-Structure Interaction (SSI) domain with an embedded surface foundation and layer interface.

# Arguments
- `filename::String`: Optional output filename base.
- `a::Number`: Characteristic foundation unit length (m).
- `fl::Number`: Foundation width factor (`width = fl * a`).
- `fs::Number`: Soil domain extent factor (`extent = fs * a`).
- `nf::Integer`: Number of elements along each side of the foundation.
- `h::Number`: Thickness/height of each soil layer.
- `nee::Integer`: Number of enclosing elements along the lateral boundaries.
- `elementOrder::Integer`: Order of elements (1 for 4-node quads, 2 for 8/9-node quads).
- `popup::Bool`: If `true`, opens the Gmsh interactive viewer.

# Returns
- `String`: Filepath to the generated `.msh` file.
"""
function mesh_ssi_double_layer(filename=""; a=1.0, fl=2.0, fs=10.0, nf=4, h=5.0, popup=false, nee=2, elementOrder=1)
    gmsh.initialize()
    try
        gmsh.model.add("soil")

        lf = fl * a
        ls = fs * a

        ne1 = nf
        ne2 = Int(round(((ls - lf) / 2) / (lf / nf)))
        ne3 = Int(round(ls / (lf / nf)))

        points = [
            1   -lf/2   -lf/2   0   # Foundation
            2   lf/2    -lf/2   0   # Foundation 
            3   lf/2    lf/2    0   # Foundation
            4   -lf/2   lf/2    0   # Foundation
            5   -ls/2   -ls/2   0   # Layer 1
            6   -lf/2   -ls/2   0   # Layer 1
            7   lf/2    -ls/2   0   # Layer 1
            8   ls/2    -ls/2   0   # Layer 1
            9   ls/2    -lf/2   0   # Layer 1
            10  ls/2    lf/2    0   # Layer 1
            11  ls/2    ls/2    0   # Layer 1
            12  lf/2    ls/2    0   # Layer 1
            13  -lf/2   ls/2    0   # Layer 1
            14  -ls/2   ls/2    0   # Layer 1
            15  -ls/2   lf/2    0   # Layer 1
            16  -ls/2   -lf/2   0   # Layer 1
            17  -ls/2   -ls/2   h   # Layer 2
            18  ls/2    -ls/2   h   # Layer 2
            19  ls/2    ls/2    h   # Layer 2
            20  -ls/2   ls/2    h   # Layer 2
            21  -ls/2   -ls/2   2h  # Layer 2 base
            22  ls/2    -ls/2   2h  # Layer 2 base
            23  ls/2    ls/2    2h  # Layer 2 base
            24  -ls/2   ls/2    2h  # Layer 2 base
        ]

        lines = [
            1   1   2   # Foundation (nf)
            2   2   3   # Foundation (nf)
            3   3   4   # Foundation (nf)
            4   4   1   # Foundation (nf)
            5   5   6   # Soil-big (ne2)
            6   6   7   # Soil-small (nf)
            7   7   8   # Soil-big (ne2)
            8   8   9   # Soil-big (ne2)
            9   9   10  # Soil-small (nf)
            10  10  11  # Soil-big (ne2)
            11  11  12  # Soil-big (ne2)
            12  12  13  # Soil-small (nf)
            13  13  14  # Soil-big (ne2)
            14  14  15  # Soil-big (ne2)
            15  15  16  # Soil-small (nf)
            16  16  5   # Soil-big (ne2)
            17  6   1   # Soil-big (ne2)
            18  7   2   # Soil-big (ne2)
            19  9   2   # Soil-big (ne2)
            20  10  3   # Soil-big (ne2)
            21  12  3   # Soil-big (ne2)
            22  13  4   # Soil-big (ne2)
            23  15  4   # Soil-big (ne2)
            24  16  1   # Soil-big (ne2)
            25  5   17  # Soil-EE (nee) layer 1
            26  8   18  # Soil-EE (nee) layer 1
            27  11  19  # Soil-EE (nee) layer 1
            28  14  20  # Soil-EE (nee) layer 1
            29  17  18  # Soil-Layer2 (ne3)
            30  18  19  # Soil-Layer2 (ne3)
            31  19  20  # Soil-Layer2 (ne3)
            32  20  17  # Soil-Layer2 (ne3)
            33  5   8   # Soil-EE (nee) layer 1
            34  8   11  # Soil-EE (nee) layer 1
            35  11  14  # Soil-EE (nee) layer 1
            36  14  5   # Soil-EE (nee) layer 1
            37  17  18  # Soil-EE (nee) layer 1
            38  18  19  # Soil-EE (nee) layer 1
            39  19  20  # Soil-EE (nee) layer 1
            40  20  17  # Soil-EE (nee) layer 1
            41  17  21  # Soil-EE (nee) layer 2
            42  18  22  # Soil-EE (nee) layer 2
            43  19  23  # Soil-EE (nee) layer 2
            44  20  24  # Soil-EE (nee) layer 2
            45  21  22  # Soil-EE (nee) layer 2
            46  22  23  # Soil-EE (nee) layer 2
            47  23  24  # Soil-EE (nee) layer 2
            48  24  21  # Soil-EE (nee) layer 2
        ]

        curves = [
            1   1   2   3   4       # Foundation
            2   5   17  -24 16      # Soil Layer 1
            3   6   18  -1  -17     # Soil Layer 1
            4   7   8   19  -18     # Soil Layer 1
            5   9   20  -2  -19     # Soil Layer 1
            6   10  11  21  -20     # Soil Layer 1
            7   12  22  -3  -21     # Soil Layer 1
            8   13  14  23  -22     # Soil Layer 1
            9   15  24  -4  -23     # Soil Layer 1
            10  33  26  -37 -25     # Side EE (layer 1)
            11  34  27  -38 -26     # Side EE (layer 1)
            12  35  28  -39 -27     # Side EE (layer 1)
            13  36  25  -40 -28     # Side EE (layer 1)
            14  29  30  31  32      # Soil Layer 2
            15  37  42  -45 -41     # Side EE (layer 2)
            16  38  43  -46 -42     # Side EE (layer 2)
            17  39  44  -47 -43     # Side EE (layer 2)
            18  40  41  -48 -44     # Side EE (layer 2)
            19  45  46  47  48      # Side EE (layer 2)
        ]

        surfaces = [-1 .* collect(1:9); collect(10:19)]

        ps, ls, cs, ss = create_points_curves_surfs(points, lines, curves, surfaces)

        make_lines_transfinite(ls[[1:4..., 6, 9, 12, 15]], nf)
        make_lines_transfinite(ls[[5, 7, 8, 10, 11, 13, 14, 16:24...]], ne2)
        make_lines_transfinite(ls[[25:28..., 33:48...]], nee)
        make_lines_transfinite(ls[29:32], ne3)

        set_squares(ss)
        gmsh.model.geo.synchronize()

        foundation = gmsh.model.addPhysicalGroup(2, [ss[1]])
        gmsh.model.setPhysicalName(2, foundation, "Foundation")
        freea = gmsh.model.addPhysicalGroup(2, ss[2:9])
        gmsh.model.setPhysicalName(2, freea, "Free Soil Layer 1")
        EE = gmsh.model.addPhysicalGroup(2, ss[10:13])
        gmsh.model.setPhysicalName(2, EE, "Enclosing Elements - Layer 1")
        interface1 = gmsh.model.addPhysicalGroup(2, [ss[14]])
        gmsh.model.setPhysicalName(2, interface1, "Interface - Layer 1 (normal ok)")
        interface2 = gmsh.model.addPhysicalGroup(2, [ss[14]])
        gmsh.model.setPhysicalName(2, interface2, "Interface - Layer 2 (invert normal)")
        EE2 = gmsh.model.addPhysicalGroup(2, ss[15:19])
        gmsh.model.setPhysicalName(2, EE2, "Enclosing Elements - Layer 2")

        # Generate and save the mesh
        gmsh.model.mesh.generate(2)
        gmsh.model.mesh.setOrder(elementOrder)

        name = filename != "" ? filename : "SoilLayers_a=$(a)_fl=$(fl)_fs=$(fs)_h=$(h),nf=$(nf)_eo=$(elementOrder)"
        file_msh = string(name, ".msh")
        file_vtk = string(name, ".vtk")

        gmsh.write(file_msh)
        gmsh.write(file_vtk)

        if popup
            gmsh.fltk.run()
        end

        return file_msh
    finally
        gmsh.finalize()
    end
end

"""
    mesh_ssi_single_layer(filename=""; a=1.0, fl=2.0, fs=10.0, nf=4, h=5.0, popup=false, nee=2, ns2=2, elementOrder=1, growth=1.0)

Generates a structured boundary element mesh for a single-layer Soil-Structure Interaction (SSI) domain with a square foundation, surrounding soil, enclosing side elements, and bottom boundary.

# Arguments
- `filename::String`: Optional output filename base.
- `a::Number`: Characteristic foundation unit length (m).
- `fl::Number`: Foundation width factor (`width = fl * a`).
- `fs::Number`: Soil domain extent factor (`extent = fs * a`).
- `nf::Integer`: Number of elements along each side of the foundation.
- `h::Number`: Height/thickness of the soil layer.
- `nee::Integer`: Number of enclosing elements along lateral boundary walls.
- `ns2::Integer`: Number of elements along the bottom square boundary.
- `growth::Number`: Radial mesh progression/growth ratio factor (>= 1.0).
- `elementOrder::Integer`: Order of elements (1 for 4-node quads, 2 for 8/9-node quads).
- `popup::Bool`: If `true`, opens the Gmsh interactive viewer.

# Returns
- `String`: Filepath to the generated `.msh` file.
"""
function mesh_ssi_single_layer(filename=""; a=1.0, fl=2.0, fs=10.0, nf=4, h=5.0, popup=false, nee=2, ns2=2, elementOrder=1, growth=1.0)
    gmsh.initialize()
    try
        gmsh.model.add("soil")

        lf = fl * a
        ls = fs * a

        ne2 = Int(round(((ls - lf) / 2) / (lf / nf)))
        growth = max(growth, 1.0)
        radial_coef = 1.0 / growth

        points = [
            1   -lf/2   -lf/2   0   # Foundation
            2   lf/2    -lf/2   0   # Foundation 
            3   lf/2    lf/2    0   # Foundation
            4   -lf/2   lf/2    0   # Foundation
            5   -ls/2   -ls/2   0   # Layer 1
            6   -lf/2   -ls/2   0   # Layer 1
            7   lf/2    -ls/2   0   # Layer 1
            8   ls/2    -ls/2   0   # Layer 1
            9   ls/2    -lf/2   0   # Layer 1
            10  ls/2    lf/2    0   # Layer 1
            11  ls/2    ls/2    0   # Layer 1
            12  lf/2    ls/2    0   # Layer 1
            13  -lf/2   ls/2    0   # Layer 1
            14  -ls/2   ls/2    0   # Layer 1
            15  -ls/2   lf/2    0   # Layer 1
            16  -ls/2   -lf/2   0   # Layer 1
            17  -ls/2   -ls/2   h   # Layer 2
            18  ls/2    -ls/2   h   # Layer 2
            19  ls/2    ls/2    h   # Layer 2
            20  -ls/2   ls/2    h   # Layer 2
        ]

        lines = [
            1   1   2   # Foundation (nf)
            2   2   3   # Foundation (nf)
            3   3   4   # Foundation (nf)
            4   4   1   # Foundation (nf)
            5   5   6   # Soil-big (ne2)
            6   6   7   # Soil-small (nf)
            7   7   8   # Soil-big (ne2)
            8   8   9   # Soil-big (ne2)
            9   9   10  # Soil-small (nf)
            10  10  11  # Soil-big (ne2)
            11  11  12  # Soil-big (ne2)
            12  12  13  # Soil-small (nf)
            13  13  14  # Soil-big (ne2)
            14  14  15  # Soil-big (ne2)
            15  15  16  # Soil-small (nf)
            16  16  5   # Soil-big (ne2)
            17  6   1   # Soil-big (ne2)
            18  7   2   # Soil-big (ne2)
            19  9   2   # Soil-big (ne2)
            20  10  3   # Soil-big (ne2)
            21  12  3   # Soil-big (ne2)
            22  13  4   # Soil-big (ne2)
            23  15  4   # Soil-big (ne2)
            24  16  1   # Soil-big (ne2)
            25  5   17  # Soil-EE (nee) layer 1
            26  8   18  # Soil-EE (nee) layer 1
            27  11  19  # Soil-EE (nee) layer 1
            28  14  20  # Soil-EE (nee) layer 1
            29  17  18  # Soil-Layer2 (ne3)
            30  18  19  # Soil-Layer2 (ne3)
            31  19  20  # Soil-Layer2 (ne3)
            32  20  17  # Soil-Layer2 (ne3)
            33  5   8   # Soil-EE (nee) layer 1
            34  8   11  # Soil-EE (nee) layer 1
            35  11  14  # Soil-EE (nee) layer 1
            36  14  5   # Soil-EE (nee) layer 1
            37  17  18  # Soil-EE (nee) layer 1
            38  18  19  # Soil-EE (nee) layer 1
            39  19  20  # Soil-EE (nee) layer 1
            40  20  17  # Soil-EE (nee) layer 1
        ]

        curves = [
            1   1   2   3   4       # Foundation
            2   5   17  -24 16      # Soil Layer 1
            3   6   18  -1  -17     # Soil Layer 1
            4   7   8   19  -18     # Soil Layer 1
            5   9   20  -2  -19     # Soil Layer 1
            6   10  11  21  -20     # Soil Layer 1
            7   12  22  -3  -21     # Soil Layer 1
            8   13  14  23  -22     # Soil Layer 1
            9   15  24  -4  -23     # Soil Layer 1
            10  33  26  -37 -25     # Side EE (layer 1)
            11  34  27  -38 -26     # Side EE (layer 1)
            12  35  28  -39 -27     # Side EE (layer 1)
            13  36  25  -40 -28     # Side EE (layer 1)
            14  29  30  31  32      # Soil Layer 2
        ]

        surfaces = [-1 .* collect(1:9); collect(10:14)]

        ps, ls, cs, ss = create_points_curves_surfs(points, lines, curves, surfaces)

        make_lines_transfinite(ls[[1:4..., 6, 9, 12, 15]], nf)
        make_lines_transfinite(ls[[5, 7, 8, 10, 11, 13, 14, 16:24...]], ne2)
        make_lines_transfinite(ls[[25:28..., 33:40...]], nee)
        make_lines_transfinite(ls[29:32], ns2)
        make_lines_transfinite(ls[17:24], ne2, "Progression", radial_coef)

        set_squares(ss)
        gmsh.model.geo.synchronize()

        foundation = gmsh.model.addPhysicalGroup(2, [ss[1]])
        gmsh.model.setPhysicalName(2, foundation, "Foundation")
        freea = gmsh.model.addPhysicalGroup(2, ss[2:9])
        gmsh.model.setPhysicalName(2, freea, "Free Soil Layer 1")
        EE = gmsh.model.addPhysicalGroup(2, ss[10:13])
        gmsh.model.setPhysicalName(2, EE, "Enclosing Elements - Layer 1")
        Bottom = gmsh.model.addPhysicalGroup(2, [ss[14]])
        gmsh.model.setPhysicalName(2, Bottom, "Bottom")

        # Generate and save the mesh
        gmsh.model.mesh.generate(2)
        gmsh.model.mesh.setOrder(elementOrder)

        name = filename != "" ? filename : "SoilSingleLayer_a=$(a)_fl=$(fl)_fs=$(fs)_h=$(h),nf=$(nf),ne2=$(ne2),growth=$(growth)_eo=$(elementOrder)"
        file_msh = string(name, ".msh")
        file_vtk = string(name, ".vtk")

        gmsh.write(file_msh)
        gmsh.write(file_vtk)

        if popup
            gmsh.fltk.run()
        end

        return file_msh
    finally
        gmsh.finalize()
    end
end

"""
    mesh_ssi_graded_surface(filename=""; a=1.0, fl=2.0, fs=10.0, nf=4, ne2=4, h=5.0, popup=false, nee=2, ns2=2, elementOrder=1, growth=1.0)

Generates a single-layer SSI mesh with radial geometric growth progression on the free soil surface and homogeneous discretization on the bottom.

# Arguments
- `filename::String`: Optional output filename base.
- `a::Number`: Foundation unit dimension (m).
- `fl::Number`: Foundation width factor (`width = fl * a`).
- `fs::Number`: Outer domain extent factor (`extent = fs * a`).
- `nf::Integer`: Number of element divisions along the foundation side.
- `ne2::Integer`: Number of radial divisions between foundation and outer boundary.
- `h::Number`: Soil layer depth.
- `nee::Integer`: Number of divisions on enclosing lateral boundaries.
- `ns2::Integer`: Number of divisions on bottom boundaries.
- `growth::Number`: Progression growth factor (>= 1.0).
- `elementOrder::Integer`: Order of elements (1 or 2).
- `popup::Bool`: If `true`, opens the Gmsh interactive viewer.

# Returns
- `String`: Filepath to the generated `.msh` file.
"""
function mesh_ssi_graded_surface(filename=""; a=1.0, fl=2.0, fs=10.0, nf=4, ne2=4, h=5.0, popup=false, nee=2, ns2=2, elementOrder=1, growth=1.0)
    gmsh.initialize()
    try
        gmsh.model.add("soil")

        lf = fl * a
        ls = fs * a

        growth = max(growth, 1.0)
        radial_coef = 1.0 / growth

        points = [
            1   -lf/2   -lf/2   0   # Foundation
            2   lf/2    -lf/2   0   # Foundation 
            3   lf/2    lf/2    0   # Foundation
            4   -lf/2   lf/2    0   # Foundation
            5   -ls/2   -ls/2   0   # Layer 1
            6   ls/2    -ls/2   0   # Layer 1
            7   ls/2    ls/2    0   # Layer 1
            8   -ls/2   ls/2    0   # Layer 1
            9   -ls/2   -ls/2   h   # Layer 2
            10  ls/2    -ls/2   h   # Layer 2
            11  ls/2    ls/2    h   # Layer 2
            12  -ls/2   ls/2    h   # Layer 2
        ]

        lines = [
            1   1   2   # Foundation (nf)
            2   2   3   # Foundation (nf)
            3   3   4   # Foundation (nf)
            4   4   1   # Foundation (nf)
            5   1   5
            6   2   6
            7   3   7
            8   4   8
            9   5   6
            10  6   7
            11  7   8
            12  8   5
            13  5   9
            14  6   10
            15  7   11
            16  8   12
            17  9   10
            18  10  11
            19  11  12
            20  12  9
            21  5   6
            22  6   7
            23  7   8
            24  8   5
            25  9   10
            26  10  11
            27  11  12
            28  12  9
        ]

        curves = [
            1   1   2   3   4       # Foundation
            2   5   9  -6  -1      # Soil Layer 1
            3   6   10 -7  -2
            4   7   11 -8  -3     # Soil Layer 1
            5   8   12 -5  -4     # Soil Layer 1
            6   21  14 -17 -13
            7   22  15 -18 -14
            8   23  16 -19 -15
            9   24  13 -20 -16
            10  25  26  27  28
        ]

        surfaces = [-1 .* collect(1:5); collect(6:10)]

        ps, ls, cs, ss = create_points_curves_surfs(points, lines, curves, surfaces)

        make_lines_transfinite(ls[[1:4..., 9:12...]], nf)
        make_lines_transfinite(ls[[5:8...]], ne2, "Progression", radial_coef)
        make_lines_transfinite(ls[[13:24...]], nee)
        make_lines_transfinite(ls[[25:28...]], ns2)

        set_squares(ss)
        gmsh.model.geo.synchronize()

        foundation = gmsh.model.addPhysicalGroup(2, [ss[1]])
        gmsh.model.setPhysicalName(2, foundation, "Foundation")
        freea = gmsh.model.addPhysicalGroup(2, ss[2:5])
        gmsh.model.setPhysicalName(2, freea, "Free Soil Layer 1")
        EE = gmsh.model.addPhysicalGroup(2, ss[6:9])
        gmsh.model.setPhysicalName(2, EE, "Enclosing Elements - Layer 1")
        Bottom = gmsh.model.addPhysicalGroup(2, [ss[10]])
        gmsh.model.setPhysicalName(2, Bottom, "Bottom")

        # Generate and save the mesh
        gmsh.model.mesh.generate(2)
        gmsh.model.mesh.setOrder(elementOrder)

        name = filename != "" ? filename : "SoilSingleLayerGrowth_a=$(a)_fl=$(fl)_fs=$(fs)_h=$(h),nf=$(nf),ne2=$(ne2),growth=$(growth)_eo=$(elementOrder)"
        file_msh = string(name, ".msh")
        file_vtk = string(name, ".vtk")

        gmsh.write(file_msh)
        gmsh.write(file_vtk)

        if popup
            gmsh.fltk.run()
        end

        return file_msh
    finally
        gmsh.finalize()
    end
end

"""
    mesh_ssi_graded_both(filename=""; a=1.0, fl=2.0, fs=10.0, nf=4, ne2=4, h=5.0, popup=false, nee=2, elementOrder=1, growth=1.0)

Generates a single-layer SSI mesh with identical graded progression on both the top ground surface and the bottom boundary surface.

# Arguments
- `filename::String`: Optional output filename base.
- `a::Number`: Foundation unit dimension (m).
- `fl::Number`: Foundation width factor (`width = fl * a`).
- `fs::Number`: Outer domain extent factor (`extent = fs * a`).
- `nf::Integer`: Number of element divisions along the foundation side.
- `ne2::Integer`: Number of radial divisions between foundation and outer boundary.
- `h::Number`: Soil layer depth.
- `nee::Integer`: Number of divisions on enclosing lateral boundaries.
- `growth::Number`: Progression growth factor (>= 1.0).
- `elementOrder::Integer`: Order of elements (1 or 2).
- `popup::Bool`: If `true`, opens the Gmsh interactive viewer.

# Returns
- `String`: Filepath to the generated `.msh` file.
"""
function mesh_ssi_graded_both(filename=""; a=1.0, fl=2.0, fs=10.0, nf=4, ne2=4, h=5.0, popup=false, nee=2, elementOrder=1, growth=1.0)
    gmsh.initialize()
    try
        gmsh.model.add("soil")

        lf = fl * a
        ls = fs * a

        growth = max(growth, 1.0)
        radial_coef = 1.0 / growth

        points = [
            1   -lf/2   -lf/2   0   # Foundation
            2   lf/2    -lf/2   0   # Foundation 
            3   lf/2    lf/2    0   # Foundation
            4   -lf/2   lf/2    0   # Foundation
            5   -ls/2   -ls/2   0   # Layer 1
            6   ls/2    -ls/2   0   # Layer 1
            7   ls/2    ls/2    0   # Layer 1
            8   -ls/2   ls/2    0   # Layer 1
            9   -lf/2   -lf/2   h   # Foundation layer 2
            10  lf/2    -lf/2   h   # Foundation layer 2
            11  lf/2    lf/2    h   # Foundation layer 2
            12  -lf/2   lf/2    h   # Foundation layer 2
            13  -ls/2   -ls/2   h   # Layer 2
            14  ls/2    -ls/2   h   # Layer 2
            15  ls/2    ls/2    h   # Layer 2
            16  -ls/2   ls/2    h   # Layer 2
        ]

        lines = [
            1   1   2   # Foundation (nf)
            2   2   3   # Foundation (nf)
            3   3   4   # Foundation (nf)
            4   4   1   # Foundation (nf)
            5   1   5   # Connection from side to foundation
            6   2   6   # Connection from side to foundation
            7   3   7   # Connection from side to foundation
            8   4   8   # Connection from side to foundation
            9   5   6   # Side of free soil - For soil surface
            10  6   7   # Side of free soil - For soil surface
            11  7   8   # Side of free soil - For soil surface
            12  8   5   # Side of free soil - For soil surface
            13  5   13  # Connection from side to bottom
            14  6   14  # Connection from side to bottom
            15  7   15  # Connection from side to bottom
            16  8   16  # Connection from side to bottom
            17  13  14  # Side of bottom for EE
            18  14  15  # Side of bottom for EE
            19  15  16  # Side of bottom for EE
            20  16  13  # Side of bottom for EE
            21  5   6   # Side of free soil - EE
            22  6   7   # Side of free soil - EE
            23  7   8   # Side of free soil - EE
            24  8   5   # Side of free soil - EE
            25  9   10  # Dupe of foundation at bottom
            26  10  11  # Dupe of foundation at bottom
            27  11  12  # Dupe of foundation at bottom
            28  12  9   # Dupe of foundation at bottom
            29  13  9   # Connection from side to foundation bottom
            30  14  10  # Connection from side to foundation bottom
            31  15  11  # Connection from side to foundation bottom
            32  16  12  # Connection from side to foundation bottom
            33  13  14  # Side of bottom
            34  14  15  # Side of bottom
            35  15  16  # Side of bottom
            36  16  13  # Side of bottom
        ]

        curves = [
            1   1   2   3   4       # Foundation
            2   5   9  -6  -1      # Soil Layer 1
            3   6   10 -7  -2
            4   7   11 -8  -3     # Soil Layer 1
            5   8   12 -5  -4     # Soil Layer 1
            6   21  14 -17 -13
            7   22  15 -18 -14
            8   23  16 -19 -15
            9   24  13 -20 -16
            10  25  26  27  28
            11  29  25 -30 -33
            12  30  26 -31 -34
            13  31  27 -32 -35
            14  32  28 -29 -36
        ]

        surfaces = [-1 .* collect(1:5); collect(6:10); -1 .* collect(11:14)]

        ps, ls, cs, ss = create_points_curves_surfs(points, lines, curves, surfaces)

        make_lines_transfinite(ls[[1:4..., 9:12..., 25:28..., 33:36...]], nf)
        make_lines_transfinite(ls[[5:8..., 29:32...]], ne2, "Progression", radial_coef)
        make_lines_transfinite(ls[[13:24...]], nee)

        set_squares(ss)
        gmsh.model.geo.synchronize()

        foundation = gmsh.model.addPhysicalGroup(2, [ss[1]])
        gmsh.model.setPhysicalName(2, foundation, "Foundation")
        freea = gmsh.model.addPhysicalGroup(2, ss[2:5])
        gmsh.model.setPhysicalName(2, freea, "Free Soil Layer 1")
        EE = gmsh.model.addPhysicalGroup(2, ss[6:9])
        gmsh.model.setPhysicalName(2, EE, "Enclosing Elements - Layer 1")
        Bottom = gmsh.model.addPhysicalGroup(2, ss[10:14])
        gmsh.model.setPhysicalName(2, Bottom, "Bottom")

        # Generate and save the mesh
        gmsh.model.mesh.generate(2)
        gmsh.model.mesh.setOrder(elementOrder)

        name = filename != "" ? filename : "SoilSingleLayerGrowth_a=$(a)_fl=$(fl)_fs=$(fs)_h=$(h),nf=$(nf),ne2=$(ne2),growth=$(growth)_eo=$(elementOrder)"
        file_msh = string(name, ".msh")
        file_vtk = string(name, ".vtk")

        gmsh.write(file_msh)
        gmsh.write(file_vtk)

        if popup
            gmsh.fltk.run()
        end

        return file_msh
    finally
        gmsh.finalize()
    end
end

# Backward-compatibility aliases
const make_mesh_soil_foundation = mesh_soil_surface
const make_mesh_SSI_layer = mesh_ssi_double_layer
const make_mesh_SSI_singleLayer = mesh_ssi_single_layer
const make_mesh_SSI_singleLayerGrowth = mesh_ssi_graded_surface
const make_mesh_SSI_singleLayerGrowth2 = mesh_ssi_graded_both