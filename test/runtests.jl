using TestItems
using TestItemRunner
@run_package_tests

@testitem "function" begin
    using StaticArrays

    v = @SVector [1, 2, 3]
    @test (@inferred swizzle(v, :x, :y, :z)) === v
    @test swizzle(v, :z, :y, :x) === @SVector [3, 2, 1]
    @test swizzle(v, :y, :y, :y) === @SVector [2, 2, 2]
    @test (@inferred swizzle(v, :y, :x)) === @SVector [2, 1]
    @test_throws "no field a" swizzle(v, :a)
    @test_throws "no field a" swizzle(v, :x, :a)

    v = @MVector [1, 2, 3]
    @test (@inferred swizzle(v, :x, :y, :z)) === @SVector [1, 2, 3]
    @test swizzle(v, :z, :y, :x) === @SVector [3, 2, 1]
    @test swizzle(v, :y, :y, :y) === @SVector [2, 2, 2]
    @test (@inferred swizzle(v, :y, :x)) === @SVector [2, 1]
    @test_throws "no field a" swizzle(v, :a)
    @test_throws "no field a" swizzle(v, :x, :a)

    struct MyVec <: FieldVector{3, Int}
        a::Int
        c::Int
        b::Int
    end

    v = MyVec(1, 2, 3)
    @test swizzle(v, :a, :b, :c) === @SVector [1, 3, 2]
    @test (@inferred swizzle(v, :c, :c)) === @SVector [2, 2]
    @test_throws "no field x" swizzle(v, :x)
    @test_throws "no field x" swizzle(v, :a, :x)

    @test swiz === swizzle
end

@testitem "macro" begin
    using StaticArrays

    v = @SVector [1, 2, 3]
    @test (@swiz v.xyz) === v
    @test (@swiz v.zx) === @SVector [3, 1]
    @test (@swiz v.yyy) === @SVector [2, 2, 2]
    @test_throws "no field w" @swiz(v.w)

    struct MyVec{T} <: FieldVector{3, T}
        a::T
        c::T
        b::T
    end

    v = MyVec(1, 2, 3)
    @test (@swiz v.acb) === @SVector [1, 2, 3]
    @test (@swiz v.cc) === @SVector [2, 2]
    @test_throws "no field x" @swiz(v.x)

    @test_throws "must be a symbol" (@eval @swiz v."x")
    @test_throws "expects property access" (@eval @swiz v + 1)
    @test_throws "expects property access" (@eval @swiz v.x + 1)
end


# @testitem "_" begin
#     import Aqua
#     Aqua.test_all(Swizzling)

#     import CompatHelperLocal as CHL
#     CHL.@check()
# end
