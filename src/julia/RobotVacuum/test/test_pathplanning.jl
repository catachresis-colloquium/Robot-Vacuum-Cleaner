"""
Tests for Path Planning module.
"""

@testset "Path Planning" begin
    @testset "A* Planner" begin
        env = create_empty_room(20, 20)
        planner = AStarPlanner(env)

        # Test path finding in empty room
        start = (5, 5)
        goal = (15, 15)
        path = find_path(planner, start, goal)

        @test path isa Vector{Tuple{Int,Int}}
        @test first(path) == start
        @test last(path) == goal
        @test length(path) - 1 == 20

        # Path should be continuous
        for i in 1:(length(path)-1)
            current = path[i]
            next = path[i+1]
            # Adjacent cells (Manhattan distance = 1)
            dist = abs(current[1] - next[1]) + abs(current[2] - next[2])
            @test dist == 1
        end
    end

    @testset "A* with Obstacles" begin
        env = create_empty_room(10, 10)

        # Create a wall
        for i in 3:7
            env.grid[i, 5] = UInt8(Obstacle)
        end

        planner = AStarPlanner(env)
        start = (2, 5)
        goal = (8, 5)
        path = find_path(planner, start, goal)

        # Should find path around obstacle
        @test path isa Vector{Tuple{Int,Int}}
        @test first(path) == start
        @test last(path) == goal
        @test length(path) - 1 == 12

        # Path should not go through obstacles
        for pos in path
            @test is_valid_position(env, pos...)
        end
    end

    @testset "A* No Path" begin
        env = create_empty_room(10, 10)

        # Create walls enclosing goal
        for i in 4:6
            env.grid[i, 4] = UInt8(Obstacle)
            env.grid[i, 6] = UInt8(Obstacle)
            env.grid[4, i] = UInt8(Obstacle)
            env.grid[6, i] = UInt8(Obstacle)
        end

        planner = AStarPlanner(env)
        start = (2, 2)
        goal = (5, 5)  # Enclosed
        path = find_path(planner, start, goal)

        # An enclosed goal has no path.
        @test isnothing(path)
    end

    @testset "Spiral Planner" begin
        env = create_empty_room(10, 10)
        planner = SpiralPlanner(env)

        start = (5, 5)
        waypoints = generate_spiral(planner, start)

        @test !isempty(waypoints)
        @test first(waypoints) == start

        # All waypoints should be valid
        for wp in waypoints
            @test is_valid_position(env, wp[1], wp[2])
        end
    end

    @testset "Zigzag Planner" begin
        env = create_empty_room(15, 15)
        planner = ZigzagPlanner(env)

        waypoints = generate_zigzag(planner)

        @test !isempty(waypoints)

        # All waypoints should be valid
        for wp in waypoints
            @test is_valid_position(env, wp[1], wp[2])
        end

        # Should cover the room systematically
        @test length(waypoints) == length(Set(waypoints)) == 13^2
    end
    # Wall following and random path generation are not implemented in Julia.
end
