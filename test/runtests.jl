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
    @test_throws "no field" swizzle(v, :a)
    @test_throws "no field" swizzle(v, :x, :a)

    v = @MVector [1, 2, 3]
    @test (@inferred swizzle(v, :x, :y, :z)) === @SVector [1, 2, 3]
    @test swizzle(v, :z, :y, :x) === @SVector [3, 2, 1]
    @test swizzle(v, :y, :y, :y) === @SVector [2, 2, 2]
    @test (@inferred swizzle(v, :y, :x)) === @SVector [2, 1]
    @test_throws "no field" swizzle(v, :a)
    @test_throws "no field" swizzle(v, :x, :a)

    struct MyVec <: FieldVector{3, Int}
        a::Int
        c::Int
        b::Int
    end

    v = MyVec(1, 2, 3)
    @test swizzle(v, :a, :b, :c) === @SVector [1, 3, 2]
    @test (@inferred swizzle(v, :c, :c)) === @SVector [2, 2]
    @test_throws "no field" swizzle(v, :x)
    @test_throws "no field" swizzle(v, :a, :x)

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
    @test_throws "no field" @swiz(v.x)

    @test_throws "must be a symbol" (@eval @swiz v."x")
    @test_throws "expects property access" (@eval @swiz v + 1)
    @test_throws "expects property access" (@eval @swiz v.x + 1)
end

@testitem "StructArray" begin
    using StaticArrays
    using StructArrays

    struct MyVec{T} <: FieldVector{3, T}
        a::T
        c::T
        b::T
    end

    svecs = StructArray([@SVector[1, 2, 3], @SVector[4, 5, 6], @SVector[7, 8, 9]])
    smyvecs = StructArray([MyVec(1, 2, 3), MyVec(4, 5, 6), MyVec(7, 8, 9)])
    
    @test (@swiz svecs.xy) isa StructArray{SVector{2, Int}}
    @test (@swiz svecs.xy) == [@SVector[1, 2], @SVector[4, 5], @SVector[7, 8]]
    @test (@swiz svecs.zyx) == [@SVector[3, 2, 1], @SVector[6, 5, 4], @SVector[9, 8, 7]]
    @test (@swiz svecs.xx) == [@SVector[1, 1], @SVector[4, 4], @SVector[7, 7]]
    @test_throws "no field" @swiz(svecs.w)

    @test (@swiz smyvecs.ac) isa StructArray{SVector{2, Int}}
    @test (@swiz smyvecs.ac) == [@SVector[1, 2], @SVector[4, 5], @SVector[7, 8]]
    
    @test (@inferred swizzle(svecs, :x, :y)) isa StructArray{SVector{2, Int}}
    @test (@inferred swizzle(smyvecs, :a, :c)) isa StructArray{SVector{2, Int}}
end


# @testitem "_" begin
#     import Aqua
#     Aqua.test_all(Swizzling)

#     import CompatHelperLocal as CHL
#     CHL.@check()
# end
