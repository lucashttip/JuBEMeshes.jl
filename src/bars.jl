"""
    mesh_bar(filename=""; neyz=4, nex=8, lx=10, ly=1, lz=1, elementOrder=1, popup=false, create_geo=true)

Generates a structured 2D quadrilateral surface mesh for a 3D homogeneous rectangular bar.

# Arguments
- `filename::String`: Optional output filename base (without extension). If empty, an informative default is generated.
- `neyz::Integer`: Number of elements along the y and z directions (transverse).
- `nex::Integer`: Number of elements along the x direction (longitudinal).
- `lx::Number`: Length in the x direction.
- `ly::Number`: Length in the y direction.
- `lz::Number`: Length in the z direction.
- `elementOrder::Integer`: Order of elements (1 for 4-node quads, 2 for 8/9-node quads).
- `popup::Bool`: If `true`, launches the Gmsh interactive GUI after generation.
- `create_geo::Bool`: If `true`, also exports an unrolled `.geo_unrolled` geometry file.

# Returns
- `String`: Filepath to the generated `.msh` file.
"""
function mesh_bar(filename=""; neyz::Integer=4, nex::Integer=8, lx::Number=10, ly::Number=1, lz::Number=1, elementOrder::Integer=1, popup::Bool=false, create_geo::Bool=true)
    gmsh.initialize()
    try
        gmsh.model.add("barra")

        points = [
            1   0   0   0
            2   0   ly  0
            3   0   ly  lz
            4   0   0   lz
            5   lx  0   0
            6   lx  ly  0
            7   lx  ly  lz
            8   lx  0   lz
        ]
        
        lines = [
            1   1   2
            2   2   3
            3   3   4
            4   4   1
            5   1   5
            6   2   6
            7   3   7
            8   4   8
            9   5   6
            10  6   7
            11  7   8
            12  8   5
        ]

        curves = [
            1   -4  -3  -2  -1
            2   9   10  11  12
            3   1   6   -9  -5
            4   2   7   -10 -6
            5   3   8   -11 -7
            6   4   5   -12 -8
        ]

        surfaces = [1, 2, 3, 4, 5, 6]

        ps, ls, cs, ss = create_points_curves_surfs(points, lines, curves, surfaces)

        make_lines_transfinite(ls, neyz)
        make_lines_transfinite(ls[5:8], nex)

        set_squares(ss)
        gmsh.model.geo.synchronize()

        fixed = gmsh.model.addPhysicalGroup(2, [ss[1]])
        gmsh.model.setPhysicalName(2, fixed, "Face on x=0")
        free = gmsh.model.addPhysicalGroup(2, ss[3:6])
        gmsh.model.setPhysicalName(2, free, "Faces parallel to x")
        forced = gmsh.model.addPhysicalGroup(2, [ss[2]])
        gmsh.model.setPhysicalName(2, forced, "Face on x=1")

        # Generate and save the mesh
        gmsh.model.mesh.generate(2)
        gmsh.model.mesh.setOrder(elementOrder)

        name = filename != "" ? filename : "homogbar_ne=$(neyz)x$(nex)_l=$(lx)x$(ly)x$(lz)_eo=$(elementOrder)"
        file_msh = string(name, ".msh")
        file_vtk = string(name, ".vtk")

        gmsh.write(file_msh)
        gmsh.write(file_vtk)

        if create_geo
            file_geo = string(name, ".geo_unrolled")
            gmsh.write(file_geo)
        end

        if popup
            gmsh.fltk.run()
        end

        return file_msh
    finally
        gmsh.finalize()
    end
end

"""
    mesh_composite_bar(L, nsections; filename="", neyz=4, nex=8, ly=1, lz=1, elementOrder=1, popup=false, create_geo=true)
    mesh_composite_bar(filename, L, nsections; neyz=4, nex=8, ly=1, lz=1, elementOrder=1, popup=false, create_geo=true)
    mesh_composite_bar(lx; filename="", neyz=4, nex=8, ly=1, lz=1, elementOrder=1, popup=false, create_geo=true)
    mesh_composite_bar(filename, lx; neyz=4, nex=8, ly=1, lz=1, elementOrder=1, popup=false, create_geo=true)
    mesh_composite_bar(lx1, lx2, lx_rest...; filename="", neyz=4, nex=8, ly=1, lz=1, elementOrder=1, popup=false, create_geo=true)
    mesh_composite_bar(filename=""; L=nothing, nsections=nothing, lx=nothing, lx1=nothing, lx2=nothing, neyz=4, nex=8, ly=1, lz=1, elementOrder=1, popup=false, create_geo=true)

Generates a structured 2D quadrilateral surface mesh for an N-subregion composite 3D bar with internal interfaces.
Supports arbitrary N-subregion specifications via multiple dispatch on:
- Total length `L` and number of equal sections `nsections`
- Vector / Tuple `lx` of segment lengths
- Positional varargs `lx1, lx2, ...`
- Keyword arguments (`L`, `nsections`, `lx`, or `lx1, lx2`)

# Arguments
- `L::Number`: Total bar length along x (divided into `nsections` equal subregions).
- `nsections::Integer`: Number of equal subregions along x.
- `lx::AbstractVector{<:Number}` or `Tuple`: Vector or tuple of subregion lengths along the x direction.
- `filename::String`: Optional output filename base (without extension).
- `neyz::Integer`: Number of elements along the y and z directions (transverse).
- `nex::Union{Integer, AbstractVector{<:Integer}, Tuple}`: Number of elements along the x direction (either uniform for all subregions or per-subregion).
- `ly::Number`: Length in the y direction.
- `lz::Number`: Length in the z direction.
- `elementOrder::Integer`: Order of elements (1 or 2).
- `popup::Bool`: If `true`, launches the Gmsh interactive GUI.
- `create_geo::Bool`: If `true`, exports a `.geo_unrolled` script.

# Returns
- `String`: Filepath to the generated `.msh` file.
"""
function _mesh_composite_bar_impl(
    filename::AbstractString,
    lx::AbstractVector{<:Number};
    neyz::Integer=4,
    nex::Union{Integer, AbstractVector{<:Integer}, Tuple{Vararg{Integer}}}=8,
    ly::Number=1,
    lz::Number=1,
    elementOrder::Integer=1,
    popup::Bool=false,
    create_geo::Bool=true,
    create_prob::Bool=false
)
    N = length(lx)
    N >= 1 || error("At least one subregion is required (length(lx) >= 1)")
    all(x -> x > 0, lx) || error("All subregion lengths in lx must be positive")

    nex_vec = if nex isa Integer
        fill(Int(nex), N)
    else
        length(nex) == N || error("Length of nex ($(length(nex))) must match number of subregions N=$N")
        Int.(collect(nex))
    end
    all(n -> n >= 1, nex_vec) || error("All element counts in nex must be >= 1")

    # Stations along x: x_stations[1] = 0, x_stations[2] = lx[1], ..., x_stations[N+1] = sum(lx)
    x_stations = [0.0; cumsum(Float64.(lx))]

    # Points: 4 points per station (k = 0..N)
    points = Matrix{Float64}(undef, 4 * (N + 1), 4)
    for k in 0:N
        xk = x_stations[k + 1]
        base_p = 4 * k
        points[base_p + 1, :] = [base_p + 1, xk, 0.0, 0.0]
        points[base_p + 2, :] = [base_p + 2, xk, ly,  0.0]
        points[base_p + 3, :] = [base_p + 3, xk, ly,  lz ]
        points[base_p + 4, :] = [base_p + 4, xk, 0.0, lz ]
    end

    # Lines:
    # Station 0 transverse lines: lines 1:4
    # For each segment k (1:N):
    #   4 longitudinal lines: 4 + 8(k-1) + 1 : 4 + 8(k-1) + 4
    #   4 transverse lines at station k: 4 + 8(k-1) + 5 : 4 + 8(k-1) + 8
    total_lines = 4 + 8 * N
    lines = Matrix{Int}(undef, total_lines, 3)

    lines[1, :] = [1, 1, 2]
    lines[2, :] = [2, 2, 3]
    lines[3, :] = [3, 3, 4]
    lines[4, :] = [4, 4, 1]

    for k in 1:N
        p_prev = 4 * (k - 1)
        p_curr = 4 * k

        l_base = 4 + 8 * (k - 1)
        # Longitudinal lines
        lines[l_base + 1, :] = [l_base + 1, p_prev + 1, p_curr + 1]
        lines[l_base + 2, :] = [l_base + 2, p_prev + 2, p_curr + 2]
        lines[l_base + 3, :] = [l_base + 3, p_prev + 3, p_curr + 3]
        lines[l_base + 4, :] = [l_base + 4, p_prev + 4, p_curr + 4]

        # Transverse lines at station k
        lines[l_base + 5, :] = [l_base + 5, p_curr + 1, p_curr + 2]
        lines[l_base + 6, :] = [l_base + 6, p_curr + 2, p_curr + 3]
        lines[l_base + 7, :] = [l_base + 7, p_curr + 3, p_curr + 4]
        lines[l_base + 8, :] = [l_base + 8, p_curr + 4, p_curr + 1]
    end

    # Curves (Curve Loops):
    # Curve 1: station 0 face: [-4, -3, -2, -1]
    # For each segment k (1:N):
    #   Curve 1 + 5(k-1) + 1: transverse face at station k (normal in +x): [T1(k), T2(k), T3(k), T4(k)]
    #   Curve 1 + 5(k-1) + 2: bottom face: [T1(k-1), L2(k), -T1(k), -L1(k)]
    #   Curve 1 + 5(k-1) + 3: right face:  [T2(k-1), L3(k), -T2(k), -L2(k)]
    #   Curve 1 + 5(k-1) + 4: top face:    [T3(k-1), L4(k), -T3(k), -L3(k)]
    #   Curve 1 + 5(k-1) + 5: left face:   [T4(k-1), L1(k), -T4(k), -L4(k)]
    total_curves = 1 + 5 * N
    curves = Matrix{Int}(undef, total_curves, 5)

    curves[1, :] = [1, -4, -3, -2, -1]

    t_line(k, i) = k == 0 ? i : (4 + 8 * (k - 1) + 4 + i)
    l_line(k, i) = 4 + 8 * (k - 1) + i

    for k in 1:N
        c_base = 1 + 5 * (k - 1)
        curves[c_base + 1, :] = [c_base + 1, t_line(k, 1), t_line(k, 2), t_line(k, 3), t_line(k, 4)]
        curves[c_base + 2, :] = [c_base + 2,  t_line(k-1, 1),  l_line(k, 2), -t_line(k, 1), -l_line(k, 1)]
        curves[c_base + 3, :] = [c_base + 3,  t_line(k-1, 2),  l_line(k, 3), -t_line(k, 2), -l_line(k, 2)]
        curves[c_base + 4, :] = [c_base + 4,  t_line(k-1, 3),  l_line(k, 4), -t_line(k, 3), -l_line(k, 3)]
        curves[c_base + 5, :] = [c_base + 5,  t_line(k-1, 4),  l_line(k, 1), -t_line(k, 4), -l_line(k, 4)]
    end

    surfaces = 1:total_curves

    gmsh.initialize()
    try
        gmsh.model.add("bar")

        ps, ls, cs, ss = create_points_curves_surfs(points, lines, curves, surfaces)

        # Transfinite lines: transverse
        make_lines_transfinite(ls[1:4], neyz)
        for k in 1:N
            trans_lines = [t_line(k, 1), t_line(k, 2), t_line(k, 3), t_line(k, 4)]
            make_lines_transfinite(ls[trans_lines], neyz)

            long_lines = [l_line(k, 1), l_line(k, 2), l_line(k, 3), l_line(k, 4)]
            make_lines_transfinite(ls[long_lines], nex_vec[k])
        end

        set_squares(ss)
        gmsh.model.geo.synchronize()

        # Physical groups
        fixed = gmsh.model.addPhysicalGroup(2, [ss[1]])
        gmsh.model.setPhysicalName(2, fixed, "Face on x=0")

        for k in 1:N
            c_base = 1 + 5 * (k - 1)
            long_surfs = ss[(c_base + 2):(c_base + 5)]
            free_k = gmsh.model.addPhysicalGroup(2, long_surfs)
            gmsh.model.setPhysicalName(2, free_k, "Faces parallel to x. Bar $k")
        end

        end_surf = ss[5 * N - 3]
        forced = gmsh.model.addPhysicalGroup(2, [end_surf])
        gmsh.model.setPhysicalName(2, forced, "Face on x = dx")

        for k in 1:(N-1)
            inter_surf = ss[1 + 5 * (k - 1) + 1]
            inter_a = gmsh.model.addPhysicalGroup(2, [inter_surf])
            inter_b = gmsh.model.addPhysicalGroup(2, [inter_surf])
            if N == 2
                gmsh.model.setPhysicalName(2, inter_a, "Interface - bar 1 (normal ok)")
                gmsh.model.setPhysicalName(2, inter_b, "Interface - bar 2 (invert normal)")
            else
                gmsh.model.setPhysicalName(2, inter_a, "Interface $k - bar $k (normal ok)")
                gmsh.model.setPhysicalName(2, inter_b, "Interface $k - bar $(k+1) (invert normal)")
            end
        end

        # Generate and save the mesh
        gmsh.model.mesh.generate(2)
        gmsh.model.mesh.setOrder(elementOrder)

        nex_str = join(nex_vec, "+")
        lx_str = join(lx, "+")
        name = filename != "" ? filename : "multibar_ne=$(neyz)x($(nex_str))_l=($(lx_str))x$(ly)x$(lz)_eo=$(elementOrder)"
        file_msh = string(name, ".msh")
        file_vtk = string(name, ".vtk")

        gmsh.write(file_msh)
        gmsh.write(file_vtk)

        if create_geo
            file_geo = string(name, ".geo_unrolled")
            gmsh.write(file_geo)
        end

        if create_prob
            file_prob = string(name, ".prob")
            write_bar_prob(file_prob, N; elementOrder=elementOrder)
        end

        if popup
            gmsh.fltk.run()
        end

        return file_msh
    finally
        gmsh.finalize()
    end
end

# Multiple dispatch methods for mesh_composite_bar / multi_bar

# Method 1: lx vector
function mesh_composite_bar(
    lx::AbstractVector{<:Number};
    filename::AbstractString="",
    neyz::Integer=4,
    nex::Union{Integer, AbstractVector{<:Integer}, Tuple{Vararg{Integer}}}=8,
    ly::Number=1,
    lz::Number=1,
    elementOrder::Integer=1,
    popup::Bool=false,
    create_geo::Bool=true,
    create_prob::Bool=false
)
    return _mesh_composite_bar_impl(
        filename,
        lx;
        neyz=neyz,
        nex=nex,
        ly=ly,
        lz=lz,
        elementOrder=elementOrder,
        popup=popup,
        create_geo=create_geo,
        create_prob=create_prob
    )
end

# Method 2: filename and lx vector
function mesh_composite_bar(
    filename::AbstractString,
    lx::AbstractVector{<:Number};
    neyz::Integer=4,
    nex::Union{Integer, AbstractVector{<:Integer}, Tuple{Vararg{Integer}}}=8,
    ly::Number=1,
    lz::Number=1,
    elementOrder::Integer=1,
    popup::Bool=false,
    create_geo::Bool=true,
    create_prob::Bool=false
)
    return _mesh_composite_bar_impl(
        filename,
        lx;
        neyz=neyz,
        nex=nex,
        ly=ly,
        lz=lz,
        elementOrder=elementOrder,
        popup=popup,
        create_geo=create_geo,
        create_prob=create_prob
    )
end

# Method 3: Tuple of lengths
function mesh_composite_bar(
    lx::Tuple{Vararg{Number}};
    filename::AbstractString="",
    kwargs...
)
    return mesh_composite_bar(collect(lx); filename=filename, kwargs...)
end

function mesh_composite_bar(
    filename::AbstractString,
    lx::Tuple{Vararg{Number}};
    kwargs...
)
    return mesh_composite_bar(filename, collect(lx); kwargs...)
end

# Method 4: Total length L and integer number of sections nsections
function mesh_composite_bar(
    L::Number,
    nsections::Integer;
    filename::AbstractString="",
    kwargs...
)
    nsections >= 1 || error("nsections must be >= 1 (got $nsections)")
    L > 0 || error("Total length L must be positive (got $L)")
    subregions = fill(Float64(L) / nsections, nsections)
    return mesh_composite_bar(subregions; filename=filename, kwargs...)
end

function mesh_composite_bar(
    filename::AbstractString,
    L::Number,
    nsections::Integer;
    kwargs...
)
    nsections >= 1 || error("nsections must be >= 1 (got $nsections)")
    L > 0 || error("Total length L must be positive (got $L)")
    subregions = fill(Float64(L) / nsections, nsections)
    return mesh_composite_bar(filename, subregions; kwargs...)
end

# Method 5: Varargs of lengths
function mesh_composite_bar(
    lx1::Number,
    lx2::Number,
    lx_rest::Number...;
    filename::AbstractString="",
    kwargs...
)
    return mesh_composite_bar([lx1, lx2, lx_rest...]; filename=filename, kwargs...)
end

# Method 6: Keyword-based / default (supports L & nsections, lx, and backward compatibility for lx1, lx2)
function mesh_composite_bar(
    filename::AbstractString="";
    L::Union{Nothing, Number}=nothing,
    nsections::Union{Nothing, Integer}=nothing,
    lx::Union{Nothing, Number, AbstractVector{<:Number}, Tuple{Vararg{Number}}}=nothing,
    lx1::Union{Nothing, Number}=nothing,
    lx2::Union{Nothing, Number}=nothing,
    neyz::Integer=4,
    nex::Union{Integer, AbstractVector{<:Integer}, Tuple{Vararg{Integer}}}=8,
    ly::Number=1,
    lz::Number=1,
    elementOrder::Integer=1,
    popup::Bool=false,
    create_geo::Bool=true,
    create_prob::Bool=false
)
    subregions = if !isnothing(nsections)
        nsections >= 1 || error("nsections must be >= 1 (got $nsections)")
        total_len = if !isnothing(L)
            Float64(L)
        elseif lx isa Number
            Float64(lx)
        else
            10.0
        end
        total_len > 0 || error("Total length must be positive (got $total_len)")
        fill(total_len / nsections, nsections)
    elseif lx isa AbstractVector || lx isa Tuple
        collect(lx)
    elseif lx isa Number
        [Float64(lx)]
    elseif !isnothing(L)
        [Float64(L)]
    elseif !isnothing(lx1) || !isnothing(lx2)
        l1 = isnothing(lx1) ? 5.0 : Float64(lx1)
        l2 = isnothing(lx2) ? 5.0 : Float64(lx2)
        [l1, l2]
    else
        [5.0, 5.0]
    end

    return _mesh_composite_bar_impl(
        filename,
        subregions;
        neyz=neyz,
        nex=nex,
        ly=ly,
        lz=lz,
        elementOrder=elementOrder,
        popup=popup,
        create_geo=create_geo,
        create_prob=create_prob
    )
end

"""
    write_bar_prob(filename, nsections; kwargs...)
    write_bar_prob(filename, lx; kwargs...)
    write_bar_prob(filename, L, nsections; kwargs...)
    write_bar_prob(nsections; filename="bar_Nsections.prob", kwargs...)

Generates a `.prob` problem definition file for JuBEM with `N` subregions/domains along x.
Configures material definitions, mesh element type, boundary conditions (including numbered internal interface conditions `i ±k`), and tag mappings.

# Arguments
- `filename::AbstractString`: Output path (e.g. `"bar.prob"`). If no `.prob` extension is present, it is appended automatically.
- `nsections::Integer` or `lx::AbstractVector`: Number of subregions or vector of subregion lengths.
- `materials`: Material list/matrix/tuple with `(E, nu, dam, rho)`. Default is `[(10.0, 0.0, 0.01, 1.0)]`.
- `mat_ids::AbstractVector{<:Integer}`: Mapping of each body `1..N` to a material ID `1..Nmat`. Default assigns material 1 (or 1:N if `length(materials) == N`).
- `elementOrder::Integer=1`: Element order (1 for linear, 2 for quadratic).
- `offset::Float64=0.4`: Collocation discontinuity offset.
- `traction::Number=1.0`: Traction applied in x on the end face at x=L.
- `problem_name::AbstractString`: Custom problem description for the header block.

# Returns
- `String`: Filepath to the generated `.prob` file.
"""
function write_bar_prob(
    filename::AbstractString,
    nsections::Integer;
    materials=[(10.0, 0.0, 0.01, 1.0)],
    mat_ids::Union{Nothing, AbstractVector{<:Integer}}=nothing,
    elementOrder::Integer=1,
    offset::Float64=0.4,
    traction::Number=1.0,
    problem_name::AbstractString=""
)
    N = nsections
    N >= 1 || error("nsections must be >= 1 (got $N)")

    filepath = endswith(filename, ".prob") ? filename : string(filename, ".prob")

    mat_list = if materials isa Tuple && length(materials) == 4
        [materials]
    elseif materials isa AbstractVector && !isempty(materials) && materials[1] isa Tuple
        materials
    elseif materials isa AbstractVector && !isempty(materials) && materials[1] isa Number
        [Tuple(materials)]
    elseif materials isa AbstractMatrix
        [Tuple(materials[i, :]) for i in axes(materials, 1)]
    else
        [(10.0, 0.0, 0.01, 1.0)]
    end

    nmat = length(mat_list)
    body_mat_ids = if !isnothing(mat_ids)
        length(mat_ids) == N || error("Length of mat_ids ($(length(mat_ids))) must equal N=$N")
        collect(mat_ids)
    else
        nmat == N ? collect(1:N) : fill(1, N)
    end

    pname = if problem_name != ""
        problem_name
    elseif N == 1
        "Barra homogenea, engastada na extremidade 1, sem tracoes superficiais nas faces laterais, tracionada em x na face oposta"
    elseif N == 2
        "Barra com divisao no meio (multi-regioes), engastada na extremidade 1, sem tracoes superficiais nas faces 2 (barra 1) e 3 (barra 2), tracionada em x na face 4, com interface nas faces 5 (barra 1) e 6 (barra 2)"
    else
        "Barra com $N sub-regioes (multi-regioes), engastada em x=0, sem tracoes superficiais nas faces laterais, tracionada em x na face final, com $(N-1) interfaces internas"
    end

    open(filepath, "w") do io
        # 1. Problem Name
        println(io, "\$ProblemName")
        println(io, pname)
        println(io, "\$EndProblemName")

        # 2. Material
        println(io, "\$Material")
        println(io, nmat)
        for mat in mat_list
            println(io, "$(mat[1]) $(mat[2]) $(mat[3]) $(mat[4])")
        end
        println(io, "\$EndMaterial")

        # 3. Mesh Type
        println(io, "\$MeshType")
        println(io, elementOrder)
        println(io, offset)
        println(io, "\$EndMeshType")

        # 4. Boundary Conditions
        nbc = N == 1 ? 3 : (3 + 2 * (N - 1))
        println(io, "\$BoundaryConditions")
        println(io, nbc)
        println(io, "1 u 0.0 u 0.0 u 0.0")
        println(io, "2 t 0.0 t 0.0 t 0.0")
        println(io, "3 t $traction t 0.0 t 0.0")
        for k in 1:(N-1)
            bc_norm = 2 + 2 * k
            bc_inv  = 3 + 2 * k
            println(io, "$bc_norm i $k i $k i $k")
            println(io, "$bc_inv i -$k i -$k i -$k")
        end
        println(io, "\$EndBoundaryConditions")

        # 5. Tag Information
        ntags = 3 * N
        println(io, "\$TagInformation")
        println(io, ntags)

        # Tag 1: Face on x=0 -> PhysTag 1, BC 1, Mat body_mat_ids[1], Body 1
        println(io, "1 1 $(body_mat_ids[1]) 1")

        # Tags 2..(N+1): Lateral faces for Bar 1..N -> PhysTag (1+b), BC 2, Mat body_mat_ids[b], Body b
        for b in 1:N
            println(io, "$(1 + b) 2 $(body_mat_ids[b]) $b")
        end

        # Tag N+2: Face on x=dx -> PhysTag N+2, BC 3, Mat body_mat_ids[N], Body N
        println(io, "$(N + 2) 3 $(body_mat_ids[N]) $N")

        # Tags (N+3)..(3N): Interfaces
        for k in 1:(N-1)
            tag_a = N + 2 * k + 1
            tag_b = N + 2 * k + 2
            bc_a = 2 + 2 * k
            bc_b = 3 + 2 * k
            body_a = k
            body_b = k + 1
            mat_a = body_mat_ids[body_a]
            mat_b = body_mat_ids[body_b]
            println(io, "$tag_a $bc_a $mat_a $body_a")
            println(io, "$tag_b $bc_b $mat_b $body_b")
        end
        println(io, "\$EndTagInformation")
    end

    return filepath
end

# Multiple dispatch overloads for write_bar_prob
function write_bar_prob(filename::AbstractString, lx::AbstractVector{<:Number}; kwargs...)
    return write_bar_prob(filename, length(lx); kwargs...)
end

function write_bar_prob(filename::AbstractString, L::Number, nsections::Integer; kwargs...)
    return write_bar_prob(filename, nsections; kwargs...)
end

function write_bar_prob(nsections::Integer; filename::AbstractString="bar_$(nsections)sections.prob", kwargs...)
    return write_bar_prob(filename, nsections; kwargs...)
end

# Backward-compatibility / alternative aliases
const generate_bar_prob = write_bar_prob
const homog_bar = mesh_bar
const multi_bar = mesh_composite_bar
