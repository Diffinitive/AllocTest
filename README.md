# AllocTest

`AllocTest` provides small test helpers for checking that Julia code does not
allocate. It provides runtime allocation measurements through `BenchmarkTools`
and allocation checks through `AllocCheck`.

The package exports:

- `@test_noalloc`
- `no_allocs`

Note: Additionally, `@ballocated` is reexported from `BenchmarkTools`.

## Installation

AllocTest is registered in the Diffinitive registry. Add that registry once,
then add the package with the Julia package manager:

```julia
import Pkg

Pkg.Registry.add(url = "https://github.com/Diffinitive/diffinitive_registry")
Pkg.add("AllocTest")
```

Alternatively, add the package directly from its repository:

```julia
import Pkg

Pkg.add(url = "https://github.com/Diffinitive/AllocTest.git")
```

## Runtime Allocation Tests

Use `@test_noalloc` when you want a `Test.@test` assertion that an expression
performs zero runtime allocations.

```julia
using Test
using AllocTest

@testset "allocation checks" begin
    @test_noalloc 1 + 1
end
```

`@test_noalloc` measures the expression with `BenchmarkTools.@ballocated` using
one sample and one evaluation, then checks that the measured allocation count is
zero.

Because `@test_noalloc` is built on `@ballocated`, it supports the same
interpolation syntax. Interpolate setup values that should not be included in
the measured expression:

```julia
@test_noalloc sum($(rand(2)))  # passes
@test_noalloc sum(rand(2))     # fails
```

The macro also forwards trailing arguments to `Test.@test`, so normal test
options such as `broken=true` can be used:

```julia
@test_noalloc collect(1:2) broken=true
```

## Inferred Allocation Checks

Use `no_allocs` when you want to check whether `AllocCheck` can prove that a
function call with a given argument type tuple does not allocate.

`no_allocs` returns a `Bool` and is expected to be used with `@test`:

```julia
using Test
using AllocTest

@test no_allocs(+, (Int, Int))
@test no_allocs(sum, (Vector{Int},))
```

The first argument is the function to check. The second argument is a tuple of
argument types, matching the signature passed to `AllocCheck.check_allocs`.

## Choosing a Check

Use `@test_noalloc` when you care about the allocations made by a particular
expression at runtime. This is useful for direct tests of concrete call sites and
for code that needs benchmark-style interpolation to keep setup work outside the
measurement.

Use `@test no_allocs(func, types)` when you want an inference-oriented check for
a function and argument type signature. This can catch allocation paths without
writing a concrete benchmark expression, but it depends on what `AllocCheck` can
prove for that method. Inference-oriented checks can also have false positives:
`no_allocs` may return `false` for code that does not allocate at runtime if
`AllocCheck` cannot prove the call is allocation-free.

## License

AllocTest is available under the MIT license. See [`LICENSE`](LICENSE).
