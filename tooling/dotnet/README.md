# Phscezario.Engineering (.NET)

Personal .NET standards packaged for NuGet:

| Item | Purpose |
|---|---|
| `buildTransitive/Phscezario.Engineering.props` | Enables `EnforceCodeStyleInBuild`, `AnalysisLevel latest-recommended` and registers the global analyzer config |
| `content/engineering.globalconfig` | Severities: `IDE0011` (braces) and `IDE0055` (formatting) as errors, nullable warnings as errors, missing or wrong XML documentation (`CS1591`, `CS1572`, `CS1573`, `CS1574`) as errors |
| `analyzers/dotnet/cs/Phscezario.Engineering.Analyzers.dll` | Roslyn analyzer `PHSE0001`: expression body (`=>`) must start on the line after the arrow |
| `analyzers/dotnet/cs/Phscezario.Engineering.Analyzers.CodeFixes.dll` | Code fix "Move expression body to the next line" |
| `templates/.editorconfig` | 4-space C#, Allman braces, mandatory braces, file-scoped namespaces |
| `templates/Directory.Build.props` | Nullable, implicit usings, warnings as errors, deterministic builds, XML documentation file; test projects skip documentation and allow `_` in test names (`CA1707`) |
| `templates/Directory.Packages.props` | Central Package Management starter |

## Install (after publishing to NuGet)

```bash
dotnet add package Phscezario.Engineering
```

Copy `templates/.editorconfig` and `templates/Directory.Build.props` to the solution root.

## Local build, test and pack

```bash
dotnet test tooling/dotnet/Phscezario.Engineering.Analyzers.Tests/Phscezario.Engineering.Analyzers.Tests.csproj
dotnet pack tooling/dotnet/Phscezario.Engineering/Phscezario.Engineering.csproj -c Release -o artifacts
dotnet nuget push artifacts/Phscezario.Engineering.1.1.0.nupkg --source https://api.nuget.org/v3/index.json --api-key <NUGET_API_KEY>
```

## Example

```csharp
public class Calculator
{
    public int Double(int value) =>
        value * 2;

    public int[] DoubleAll(int[] values)
    {
        if (values.Length == 0)
        {
            return values;
        }

        return values.Select(value =>
            value * 2).ToArray();
    }
}
```

Not allowed (`PHSE0001`):

```csharp
public int Double(int value) => value * 2;
var doubled = values.Select(value => value * 2);
```
