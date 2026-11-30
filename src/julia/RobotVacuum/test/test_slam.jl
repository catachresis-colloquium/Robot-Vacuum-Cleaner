"""
Tests for SLAM module.
"""

@testset "SLAM" begin
    @testset "OccupancyGrid" begin
        grid = OccupancyGrid(100, 80, 0.1)

        @test size(grid.grid) == (80, 100)
        @test grid.resolution == 0.1
        @test all(iszero, grid.grid)
    end

    @testset "Particle" begin
        particle = Particle(
            Pose(10.0, 20.0, π/3),
            0.8
        )

        @test particle.pose.x == 10.0
        @test particle.pose.y == 20.0
        @test particle.pose.theta ≈ π/3
        @test particle.weight == 0.8
    end

    @testset "ParticleFilter" begin
        pf = ParticleFilter(100)

        @test length(pf.particles) == 100

        # All particles should have normalized weights
        total_weight = sum(p.weight for p in pf.particles)
        @test total_weight ≈ 1.0

        # Particles start at the origin.
        for particle in pf.particles
            @test particle.pose.x == 0.0
            @test particle.pose.y == 0.0
            @test particle.weight > 0.0
        end
    end

    @testset "Weighted Pose Estimate" begin
        slam = SLAM(50, 50, 0.05, 2)
        particles = slam.particle_filter.particles
        particles[1] = Particle(Pose(0.0, 4.0, 0.0), 0.25)
        particles[2] = Particle(Pose(4.0, 0.0, 1.0), 0.75)

        pose = get_pose(slam)
        @test pose.x ≈ 3.0
        @test pose.y ≈ 1.0
        @test pose.theta ≈ 0.75
    end

    @testset "SLAM Integration" begin
        slam = SLAM(50, 50)

        @test size(get_map(slam)) == (50, 50)
        @test !isnothing(slam.particle_filter)
        @test length(slam.particle_filter.particles) > 0
    end
    # Motion prediction, sensor updates, and resampling remain unimplemented.
end
