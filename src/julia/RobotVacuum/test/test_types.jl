"""
Tests for core types module.
"""

@testset "Types" begin
    @testset "Position" begin
        p1 = Position(0.0, 0.0)
        p2 = Position(3.0, 4.0)

        @test p1.x == 0.0
        @test p1.y == 0.0
        @test p2.x == 3.0
        @test p2.y == 4.0

        # Test distance calculation
        @test distance(p1, p2) ≈ 5.0
        @test distance(p2, p1) ≈ 5.0
        @test distance(p1, p1) ≈ 0.0
    end

    @testset "Velocity" begin
        v = Velocity(1.0, 2.0)
        @test v.vx == 1.0
        @test v.vy == 2.0

        # Test magnitude
        @test magnitude(v) ≈ sqrt(5.0)
    end

    @testset "Pose" begin
        pose = Pose(10.0, 20.0, π/4)
        @test pose.x == 10.0
        @test pose.y == 20.0
        @test pose.theta ≈ π/4
    end

    @testset "SensorData" begin
        sensors = SensorData()

        @test !sensors.obstacle_front
        @test !sensors.cliff_detected
        @test !sensors.bumper_triggered
        @test isinf(sensors.distance_front)
    end

    @testset "RobotStats" begin
        stats = RobotStats(100.0, 50, 10.0, 2, 0, 0)
        @test stats.total_distance == 100.0
        @test stats.area_cleaned == 50.0
        @test stats.battery_cycles == 2
        @test stats.cleaning_time == 10.0
    end
end
