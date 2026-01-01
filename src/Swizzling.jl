module Swizzling

export swizzle, swiz

using StaticArrays: SVector, StaticArray

@inline swizzle(v::StaticArray, s::Vararg{Symbol, N}) where {N} = SVector{N}(ntuple(i -> getproperty(v, s[i]), Val(N)))

const swiz = swizzle

end
