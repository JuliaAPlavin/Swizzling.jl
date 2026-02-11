# Swizzling.jl

[Swizzling](https://en.wikipedia.org/wiki/Swizzling_(computer_graphics)) for Julia — select, reorder, and repeat components of vectors using a familiar syntax inspired by graphics shading languages.

Zero-cost: compiles down to the same code as manually writing out the reordered construction. For `isbits` types like `SVector`s, swizzling is generally completely free.

## Usage

Works out of the box with `StaticArrays`:

```julia
using Swizzling, StaticArrays

v = SVector(1, 2, 3)   # x=1, y=2, z=3

@swiz v.xy    # SVector(1, 2)     — select a subset
@swiz v.zyx   # SVector(3, 2, 1)  — reverse order
@swiz v.yyy   # SVector(2, 2, 2)  — repeat components
@swiz v.xzxz  # SVector(1, 3, 1, 3)
```

Custom `FieldVector` types with single-character field names work just as well:

```julia
struct Polar <: FieldVector{3, Float64}
    r::Float64
    θ::Float64
    φ::Float64
end

p = Polar(1.0, 0.5, 0.3)

@swiz p.rθ    # SVector(1.0, 0.5)    — select r and θ
@swiz p.φφr   # SVector(0.3, 0.3, 1.0)
```

Swizzling a `StructArray` of vectors applies element-wise:

```julia
using StructArrays

points = StructArray([@SVector[1, 2, 3], @SVector[4, 5, 6]])

@swiz points.zx   # StructArray of SVector(3, 1) and SVector(6, 4)
```

Since the macro splits a property name into individual characters, it naturally assumes single-letter field names (like `x`, `y`, `z`). For multi-letter fields, use the function interface directly: `swizzle(obj, :lat, :lon)`.

`@swizzle` is the full name for the macro — `@swiz` is just a convenient alias.

## Extending

Under the hood, `@swiz v.xyz` expands to a call to `swizzle(v, :x, :y, :z)`. To add swizzling support for your own types, define a method of `swizzle`.\
If there's a common type you think should be supported out of the box, PRs are welcome!
