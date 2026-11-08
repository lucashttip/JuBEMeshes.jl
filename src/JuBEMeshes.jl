module JuBEMeshes

import Gmsh: gmsh

include("auxfunctions.jl")
include("bars.jl")
include("soils.jl")

# Primary clean API
export mesh_bar,
       mesh_composite_bar,
       write_bar_prob,
       generate_bar_prob,
       mesh_soil_surface,
       mesh_ssi_double_layer,
       mesh_ssi_single_layer,
       mesh_ssi_graded_surface,
       mesh_ssi_graded_both,
       with_gmsh

# Backward compatibility aliases
export homog_bar,
       multi_bar,
       make_mesh_soil_foundation,
       make_mesh_SSI_layer,
       make_mesh_SSI_singleLayer,
       make_mesh_SSI_singleLayerGrowth,
       make_mesh_SSI_singleLayerGrowth2

end
