"""
Tests for Environment module.
"""

@testset "Environment" begin
    @testset "Environment Creation" begin
        env = Environment(20, 30)

        @test env.width == 20
        @test env.height == 30
        @test size(env.grid) == (30, 20)  # height x width
        @test size(env.dirt_map) == (30, 20)
    end

    @testset "Cell Traversability" begin
        env = Environment(10, 10)
        env.grid[5, 4] = UInt8(Obstacle)
        env.grid[3, 2] = UInt8(Cliff)
        env.grid[7, 6] = UInt8(Dock)

        @test !is_valid_position(env, 4, 5)
        @test !is_valid_position(env, 2, 3)
        @test is_valid_position(env, 6, 7)
        @test is_valid_position(env, 1, 1)
    end

    @testset "Boundary Checking" begin
        env = Environment(10, 10)

        @test is_valid_position(env, 1, 1) == true
        @test is_valid_position(env, 5, 5) == true
        @test is_valid_position(env, 10, 10) == true

        @test is_valid_position(env, -1, 5) == false
        @test is_valid_position(env, 5, -1) == false
        @test is_valid_position(env, 11, 5) == false
        @test is_valid_position(env, 5, 11) == false
    end

    @testset "Dirt Management" begin
        env = Environment(10, 10)
        @test is_dirty(env, 4, 5)

        clean_cell!(env, 4, 5)
        @test !is_dirty(env, 4, 5)
        @test is_dirty(env, 5, 4)
    end

    @testset "Cleaning Percentage" begin
        env = Environment(10, 10)
        # 10x10 = 100 cells total

        # No cells cleaned
        @test get_cleaning_percentage(env) == 0.0

        # Clean some cells
        for y in 1:5, x in 1:5
            clean_cell!(env, x, y)
        end
        @test get_cleaning_percentage(env) ≈ 25.0

        # Clean all cells
        for y in 1:10, x in 1:10
            clean_cell!(env, x, y)
        end
        @test get_cleaning_percentage(env) ≈ 100.0
    end

    @testset "Room Generation" begin
        # Test empty room
        env = create_empty_room(15, 20)
        @test env.width == 15
        @test env.height == 20

        # Only the interior is free.
        free_count = sum(env.grid .== UInt8(Free))
        @test free_count == 13 * 18

        # Test furnished room
        env = create_room_with_furniture(20, 20, 5)
        @test env.width == 20
        @test env.height == 20

        # Should have some obstacles
        obstacle_count = sum(env.grid .== UInt8(Obstacle))
        @test obstacle_count > 2 * 20 + 2 * 18
    end

    @testset "Environment Step" begin
        env = Environment(10, 10)
        initial_time = env.sim_time

        step!(env)

        @test env.sim_time ≈ initial_time + 0.1
    end

    @testset "Multiple Environments" begin
        env1 = Environment(10, 10)
        env2 = Environment(20, 20)

        @test env1.width != env2.width
        @test env1.height != env2.height

        # Modifications to one shouldn't affect the other
        env1.grid[5, 5] = UInt8(Obstacle)
        @test !is_valid_position(env1, 5, 5)
        @test is_valid_position(env2, 5, 5)
    end
end
