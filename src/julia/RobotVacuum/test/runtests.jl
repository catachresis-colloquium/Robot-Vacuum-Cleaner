"""
Main test runner for RobotVacuum Julia package.
"""

using Test
using RobotVacuum
using RobotVacuum: distance, magnitude, Idle, Cleaning, ReturningToDock, Charging,
    Error, Stuck, Auto, Spot, Edge, Spiral, Free, Obstacle, Cliff, Dock, Particle

@testset "RobotVacuum.jl" begin
    include("test_types.jl")
    include("test_robot.jl")
    include("test_environment.jl")
    include("test_pathplanning.jl")
    include("test_slam.jl")
    include("test_simulator.jl")
end
