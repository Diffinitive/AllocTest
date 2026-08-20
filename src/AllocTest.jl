module AllocTest

using BenchmarkTools
using AllocCheck

export @test_noalloc
export @ballocated
export no_allocs


macro test_noalloc(expr, test_args...)
    ballocated = Expr(
        :macrocall,
        Symbol("@ballocated"),
        __source__,
        expr,
        :(samples = 1),
        :(evals = 1),
    )
    test_expr = Expr(:call, :(==), ballocated, 0)
    return esc(Expr(:macrocall, Symbol("@test"), __source__, test_expr, test_args...))
end

no_allocs(func, types) = isempty(check_allocs(func, types))

end # module AllocTest
