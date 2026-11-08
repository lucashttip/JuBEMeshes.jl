using JuBEMeshes
using Test

@testset "JuBEMeshes.jl Test Suite" begin
    # Use a temporary directory to avoid leaving output files in the repository
    test_dir = mktempdir()
    cd(test_dir) do
        @testset "Bar Meshes" begin
            # Homogeneous bar - new API
            msh1 = mesh_bar("bar_homog_test"; neyz=2, nex=4, lx=5.0, ly=1.0, lz=1.0, elementOrder=1, popup=false)
            @test isfile(msh1)
            @test isfile("bar_homog_test.vtk")
            @test isfile("bar_homog_test.geo_unrolled")
            @test filesize(msh1) > 0

            # Homogeneous bar - alias
            msh1_alias = homog_bar("bar_homog_alias"; neyz=2, nex=4, lx=5.0, ly=1.0, lz=1.0, elementOrder=1, popup=false)
            @test isfile(msh1_alias)

            # Composite bar - new API
            msh2 = mesh_composite_bar("bar_comp_test"; neyz=2, nex=3, lx1=3.0, lx2=3.0, ly=1.0, lz=1.0, elementOrder=1, popup=false)
            @test isfile(msh2)
            @test isfile("bar_comp_test.vtk")
            @test isfile("bar_comp_test.geo_unrolled")
            @test filesize(msh2) > 0

            # Composite bar - alias
            msh2_alias = multi_bar("bar_comp_alias"; neyz=2, nex=3, lx1=3.0, lx2=3.0, ly=1.0, lz=1.0, elementOrder=1, popup=false)
            @test isfile(msh2_alias)

            # N-subregion composite bar - vector dispatch (3 subregions)
            msh3_vec = mesh_composite_bar([2.0, 3.0, 4.0]; filename="bar_3sub_vec", neyz=2, nex=[2, 3, 4], ly=1.0, lz=1.0)
            @test isfile(msh3_vec)
            @test isfile("bar_3sub_vec.vtk")
            @test isfile("bar_3sub_vec.geo_unrolled")
            @test filesize(msh3_vec) > 0

            # N-subregion composite bar - alias with filename & vector dispatch
            msh3_alias = multi_bar("bar_3sub_alias", [2.0, 3.0, 4.0]; neyz=2, nex=3, ly=1.0, lz=1.0)
            @test isfile(msh3_alias)
            @test filesize(msh3_alias) > 0

            # N-subregion composite bar - tuple dispatch
            msh3_tup = mesh_composite_bar((2.0, 3.0, 4.0); filename="bar_3sub_tup", neyz=2, nex=3)
            @test isfile(msh3_tup)
            @test filesize(msh3_tup) > 0

            # N-subregion composite bar - varargs dispatch (4 subregions)
            msh4_vararg = multi_bar(1.0, 2.0, 3.0, 4.0; filename="bar_4sub_varargs", neyz=2, nex=[2, 2, 2, 2])
            @test isfile(msh4_vararg)
            @test filesize(msh4_vararg) > 0

            # N-subregion composite bar - keyword lx dispatch
            msh_kw = mesh_composite_bar("bar_kw_lx"; lx=[2.5, 2.5, 5.0], neyz=2, nex=[2, 2, 4])
            @test isfile(msh_kw)
            @test filesize(msh_kw) > 0

            # N-subregion composite bar - total length L and nsections positional dispatch
            msh_ln = multi_bar(10.0, 5; filename="bar_5sec_ln", neyz=2, nex=3)
            @test isfile(msh_ln)
            @test isfile("bar_5sec_ln.vtk")
            @test filesize(msh_ln) > 0

            # N-subregion composite bar - filename, L, nsections positional dispatch
            msh_fn_ln = mesh_composite_bar("bar_3sec_fn_ln", 9.0, 3; neyz=2, nex=4)
            @test isfile(msh_fn_ln)
            @test filesize(msh_fn_ln) > 0

            # N-subregion composite bar - keyword L & nsections dispatch
            msh_kw_ln = multi_bar("bar_kw_ln"; L=12.0, nsections=4, neyz=2, nex=2)
            @test isfile(msh_kw_ln)
            @test filesize(msh_kw_ln) > 0

            # Composite bar with create_prob=true
            msh_prob = mesh_composite_bar("bar_with_prob", [3.0, 3.0]; neyz=2, nex=2, create_prob=true)
            @test isfile(msh_prob)
            @test isfile("bar_with_prob.prob")
            @test filesize("bar_with_prob.prob") > 0

            # Direct write_bar_prob / generate_bar_prob tests
            prob2 = write_bar_prob("bar_2sub.prob", 2)
            @test isfile(prob2)
            content2 = read(prob2, String)
            @test occursin("\$BoundaryConditions\n5\n", content2)
            @test occursin("4 i 1 i 1 i 1", content2)
            @test occursin("5 i -1 i -1 i -1", content2)
            @test occursin("\$TagInformation\n6\n", content2)
            @test occursin("5 4 1 1\n6 5 1 2", content2)

            prob3 = generate_bar_prob("bar_3sub.prob", 3)
            @test isfile(prob3)
            content3 = read(prob3, String)
            @test occursin("\$BoundaryConditions\n7\n", content3)
            @test occursin("4 i 1 i 1 i 1\n5 i -1 i -1 i -1", content3)
            @test occursin("6 i 2 i 2 i 2\n7 i -2 i -2 i -2", content3)
            @test occursin("\$TagInformation\n9\n", content3)
            @test occursin("6 4 1 1\n7 5 1 2\n8 6 1 2\n9 7 1 3", content3)
        end

        @testset "Soil and Foundation Meshes" begin
            # Soil surface foundation
            msh_sf = mesh_soil_surface("soil_surf_test"; a=1.0, fl=2.0, fs=6.0, nf=4, ns=2, popup=false)
            @test isfile(msh_sf)
            @test isfile("soil_surf_test.vtk")
            @test filesize(msh_sf) > 0

            # Soil surface foundation alias
            msh_sf_alias = make_mesh_soil_foundation("soil_surf_alias"; a=1.0, fl=2.0, fs=6.0, nf=4, ns=2, popup=false)
            @test isfile(msh_sf_alias)

            # SSI double layer - new API
            msh_ssi2 = mesh_ssi_double_layer("ssi_double_test"; a=1.0, fl=2.0, fs=6.0, nf=2, h=3.0, popup=false, nee=2)
            @test isfile(msh_ssi2)
            @test isfile("ssi_double_test.vtk")
            @test filesize(msh_ssi2) > 0

            # SSI double layer - alias
            msh_ssi2_alias = make_mesh_SSI_layer("ssi_double_alias"; a=1.0, fl=2.0, fs=6.0, nf=2, h=3.0, popup=false, nee=2)
            @test isfile(msh_ssi2_alias)

            # SSI single layer - new API
            msh_ssi1 = mesh_ssi_single_layer("ssi_single_test"; a=1.0, fl=2.0, fs=6.0, nf=2, h=3.0, popup=false, nee=2, ns2=2, growth=1.5)
            @test isfile(msh_ssi1)
            @test isfile("ssi_single_test.vtk")
            @test filesize(msh_ssi1) > 0

            # SSI single layer - alias
            msh_ssi1_alias = make_mesh_SSI_singleLayer("ssi_single_alias"; a=1.0, fl=2.0, fs=6.0, nf=2, h=3.0, popup=false, nee=2, ns2=2, growth=1.5)
            @test isfile(msh_ssi1_alias)

            # SSI graded surface - new API
            msh_gs = mesh_ssi_graded_surface("ssi_gs_test"; a=1.0, fl=2.0, fs=6.0, nf=2, ne2=2, h=3.0, popup=false, nee=2, ns2=2, growth=1.2)
            @test isfile(msh_gs)
            @test isfile("ssi_gs_test.vtk")
            @test filesize(msh_gs) > 0

            # SSI graded surface - alias
            msh_gs_alias = make_mesh_SSI_singleLayerGrowth("ssi_gs_alias"; a=1.0, fl=2.0, fs=6.0, nf=2, ne2=2, h=3.0, popup=false, nee=2, ns2=2, growth=1.2)
            @test isfile(msh_gs_alias)

            # SSI graded both - new API
            msh_gb = mesh_ssi_graded_both("ssi_gb_test"; a=1.0, fl=2.0, fs=6.0, nf=2, ne2=2, h=3.0, popup=false, nee=2, growth=1.2)
            @test isfile(msh_gb)
            @test isfile("ssi_gb_test.vtk")
            @test filesize(msh_gb) > 0

            # SSI graded both - alias
            msh_gb_alias = make_mesh_SSI_singleLayerGrowth2("ssi_gb_alias"; a=1.0, fl=2.0, fs=6.0, nf=2, ne2=2, h=3.0, popup=false, nee=2, growth=1.2)
            @test isfile(msh_gb_alias)
        end
    end
end
