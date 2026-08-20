using Test
using AllocTest

struct AbstractContainer
    item
end

function container_function(c::AbstractContainer)
    return AbstractContainer(c.item+1)
end

@testset "AllocTest" begin
    @testset "@test_noalloc" begin
        @test_noalloc 1+1
        @test_noalloc collect(1:2)
        @test_noalloc AbstractContainer(1)
        @test_noalloc container_function(AbstractContainer(1))
    end

    @testset "no_allocs" begin
        @test no_allocs(+,(Int,Int))
        @test no_allocs(collect, (UnitRange{Int64},))
        @test no_allocs(container_function, (AbstractContainer,))
    end
end
