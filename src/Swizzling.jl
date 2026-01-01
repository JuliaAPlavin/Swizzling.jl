module Swizzling

export swizzle, swiz, @swizzle, @swiz

using StaticArrays: SVector, StaticArray, FieldVector
using StructArrays: StructArray

@inline function swizzle(v::StaticArray, s::Vararg{Symbol, N}) where {N}
    props = propertynames(v)
    SVector{N}(ntuple(Val(N)) do i
        ix = findfirst(==(s[i]), props)
        ix === nothing && error("no field $(s[i]) in $v")
        v[ix]
    end)
end

# simpler version for FieldVectors
# in principle, this works for all StaticArrays, but triggers instability in getproperty() for SVector/MVector because they also have .data
@inline swizzle(v::FieldVector, s::Vararg{Symbol, N}) where {N} = SVector{N}(ntuple(i -> getproperty(v, s[i]), Val(N)))

# support for StructArray of SVectors
@inline swizzle(sa::StructArray{<:StaticArray}, s::Vararg{Symbol, N}) where {N} = StructArray(map(v -> swizzle(v, s...), sa))

const swiz = swizzle

macro swizzle(ex)
    Base.isexpr(ex, :., 2) || error("@swizzle macro expects property access expression, like myobj.abc")
    fullprop = ex.args[2]
    fullprop isa QuoteNode && (fullprop.value isa Symbol) || error("property in @swizzle must be a symbol, got $fullprop")
    fullprop = fullprop.value::Symbol

    obj = ex.args[1]
    chars = collect(String(fullprop))

    selectors = map(c -> QuoteNode(Symbol(c)), chars)
    return Expr(:call, GlobalRef(Swizzling, :swizzle), esc(obj), selectors...)
end

const var"@swiz" = var"@swizzle"

end
