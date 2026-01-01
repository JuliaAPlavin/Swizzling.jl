module StaticArraysExt

import Swizzling: swizzle
using StaticArrays: SVector, StaticArray, FieldVector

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

end
