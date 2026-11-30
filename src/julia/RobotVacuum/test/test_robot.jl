"""
Tests for Robot module.
"""

@testset "Robot" begin
    @testset "Robot Creation" begin
        pos = Position(10.0, 10.0)
        robot = Robot(pos)

        @test robot.position.x == 10.0
        @test robot.position.y == 10.0
        @test robot.battery_level == 100.0
        @test robot.state == Idle
        @test robot.mode == Auto
        @test robot.stats.total_distance == 0.0
    end

    @testset "Robot Movement" begin
        robot = Robot(Position(0.0, 0.0))
        initial_battery = robot.battery_level

        # Move robot
        success = move_robot!(robot, 3.0, 4.0)

        @test success == true
        @test robot.position.x == 3.0
        @test robot.position.y == 4.0
        @test robot.battery_level < initial_battery
        @test robot.stats.total_distance ≈ 5.0
    end

    @testset "Battery Management" begin
        robot = Robot(Position(0.0, 0.0))
        robot.battery_level = 5.0

        @test should_return_to_dock(robot) == true

        robot.battery_level = 50.0
        @test should_return_to_dock(robot) == false
    end

    @testset "Charging" begin
        robot = Robot(Position(0.0, 0.0))
        robot.battery_level = 50.0
        robot.state = Charging

        # Charge should increase battery
        initial_battery = robot.battery_level
        @test !charge!(robot)

        @test robot.battery_level > initial_battery
        @test robot.battery_level <= 100.0

        # Charge to full
        robot.battery_level = 99.0
        is_full = charge!(robot)
        @test is_full == true
        @test robot.battery_level == 100.0
    end

    @testset "Sensor Data" begin
        robot = Robot(Position(5.0, 5.0))
        other = Robot(Position(5.0, 5.0))

        robot.sensor_data.distance_front = 1.5
        robot.sensor_data.obstacle_front = true

        @test robot.sensor_data.distance_front == 1.5
        @test robot.sensor_data.obstacle_front
        @test !other.sensor_data.obstacle_front
    end

    @testset "Robot States" begin
        robot = Robot(Position(0.0, 0.0))

        @test robot.state == Idle

        robot.state = Cleaning
        @test robot.state == Cleaning

        robot.state = ReturningToDock
        @test robot.state == ReturningToDock

        robot.state = Charging
        @test robot.state == Charging

        robot.state = Error
        @test robot.state == Error

        robot.state = Stuck
        @test robot.state == Stuck
    end

    @testset "Cleaning Modes" begin
        robot = Robot(Position(0.0, 0.0))

        robot.mode = Auto
        @test robot.mode == Auto

        robot.mode = Spot
        @test robot.mode == Spot

        robot.mode = Edge
        @test robot.mode == Edge

        robot.mode = Spiral
        @test robot.mode == Spiral
    end
end
