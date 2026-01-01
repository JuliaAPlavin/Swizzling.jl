module StructArraysExt

import Swizzling: swizzle
using StructArrays: StructArray

# support for StructArray with any eltype
@inline swizzle(sa::StructArray, s::Vararg{Symbol, N}) where {N} = StructArray(map(v -> swizzle(v, s...), sa))

end
