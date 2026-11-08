# JuBEMeshes

[![Stable](https://img.shields.io/badge/docs-stable-blue.svg)](https://lucashttip.github.io/JuBEMeshes.jl/stable/)
[![Dev](https://img.shields.io/badge/docs-dev-blue.svg)](https://lucashttip.github.io/JuBEMeshes.jl/dev/)
[![Build Status](https://github.com/lucashttip/JuBEMeshes.jl/actions/workflows/CI.yml/badge.svg?branch=main)](https://github.com/lucashttip/JuBEMeshes.jl/actions/workflows/CI.yml?query=branch%3Amain)
[![Coverage](https://codecov.io/gh/lucashttip/JuBEMeshes.jl/branch/main/graph/badge.svg)](https://codecov.io/gh/lucashttip/JuBEMeshes.jl)

**JuBEMeshes.jl** is an auxiliary package for [JuBEM.jl](https://github.com/lucashttip/JuBEM.jl) that generates structured and graded 2D quadrilateral surface meshes for 3D Boundary Element Method (BEM) numerical simulations.

JuBEMeshes uses the [Gmsh.jl](https://github.com/JuliaFEM/Gmsh.jl) API to generate meshes using [Gmsh](https://gmsh.info/), exporting `.msh`, `.vtk` (ParaView), and `.geo_unrolled` files with pre-configured physical groups for boundary conditions.

## Installation

```julia
using Pkg
Pkg.add(url="https://github.com/lucashttip/JuBEMeshes.jl")
```

---

## Function Reference

### 1. Bar Meshes

#### Homogeneous Bar: `mesh_bar` (alias: `homog_bar`)
Generates a structured surface mesh for a 3D rectangular bar.

```julia
using JuBEMeshes

mesh_bar("bar"; neyz=4, nex=8, lx=10, ly=1, lz=1, elementOrder=1, popup=false)
```

#### Composite Bar: `mesh_composite_bar` (alias: `multi_bar`)
Generates an $N$-subregion composite bar surface mesh with internal interfaces between segments along $x$.
Supports arbitrary $N$-subregion specifications via multiple dispatch:

```julia
# 1. Positional total length and number of equal sections
multi_bar(10.0, 5; nex=4, neyz=2, filename="bar_5sections")
mesh_composite_bar("bar_3sections", 12.0, 3; nex=4)

# 2. Positional vector of subregion lengths (with per-segment element counts)
mesh_composite_bar([3.0, 4.0, 5.0]; nex=[3, 4, 5], neyz=4, ly=1, lz=1, filename="multi_bar_3seg")

# 3. Positional varargs of subregion lengths
multi_bar(2.0, 3.0, 4.0; nex=4, neyz=2)

# 4. Positional tuple or keyword lx / L & nsections
mesh_composite_bar((5.0, 5.0, 5.0); nex=4)
multi_bar("composite_bar"; L=10.0, nsections=5, neyz=4, nex=8)
multi_bar("composite_bar"; lx=[5.0, 5.0], neyz=4, nex=8, ly=1, lz=1)

# 5. Backward-compatible 2-domain keyword interface
multi_bar("composite_bar"; neyz=4, nex=8, lx1=5, lx2=5, ly=1, lz=1, popup=false)
```

---

### 2. Soil & Soil-Structure Interaction (SSI) Meshes

#### Soil Surface Foundation: `mesh_soil_surface` (alias: `make_mesh_soil_foundation`)
Generates a 2D surface mesh containing a central square foundation surrounded by 4 soil trapezoids.

```julia
mesh_soil_surface("soil_surface"; a=1.0, fl=2.0, fs=10.0, nf=18, ns=9, popup=false)
```

#### Double-Layer SSI: `mesh_ssi_double_layer` (alias: `make_mesh_SSI_layer`)
Generates a two-layer soil mesh with an embedded surface foundation, layer interface, and enclosing lateral boundary elements.

```julia
mesh_ssi_double_layer("ssi_double"; a=1.0, fl=2.0, fs=8.0, nf=4, h=6.0, nee=4, popup=false)
```

#### Single-Layer SSI: `mesh_ssi_single_layer` (alias: `make_mesh_SSI_singleLayer`)
Generates a single-layer soil domain with a foundation, lateral enclosing elements, and bottom boundary.

```julia
mesh_ssi_single_layer("ssi_single"; a=1.0, fl=2.0, fs=8.0, nf=4, h=4.0, nee=4, ns2=16, growth=2.0, popup=false)
```

#### Graded Single-Layer SSI: `mesh_ssi_graded_surface` & `mesh_ssi_graded_both`
- `mesh_ssi_graded_surface` (alias: `make_mesh_SSI_singleLayerGrowth`): Radial geometric growth progression on the free soil surface.
- `mesh_ssi_graded_both` (alias: `make_mesh_SSI_singleLayerGrowth2`): Identical graded progression on both top surface and bottom base.

```julia
mesh_ssi_graded_surface("ssi_graded"; a=1.0, fl=2.0, fs=10.0, nf=4, ne2=4, h=5.0, growth=1.5, popup=false)
```

---

### Geometric Parameter Guide

| Parameter | Meaning |
| :--- | :--- |
| `a` | Foundation characteristic scale length in meters (default `1.0`). |
| `fl` | Foundation side dimension multiplier (`width = fl * a`). |
| `fs` | Soil outer domain dimension multiplier (`width = fs * a`). |
| `h` | Depth/thickness of the soil layer(s). |
| `nf` | Number of element subdivisions along the foundation edge. |
| `nee` | Number of enclosing elements along the outer lateral boundary walls. |
| `growth` | Geometric progression ratio factor ($\ge 1.0$) for graded elements. |
| `elementOrder` | `1` for linear 4-node quads; `2` for quadratic 8/9-node quads. |
| `popup` | `true` to launch the interactive Gmsh FLTK GUI, `false` for headless batch generation. |