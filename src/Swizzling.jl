module Swizzling

export swizzle, swiz, @swizzle, @swiz

function swizzle end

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
