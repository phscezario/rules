using System.Collections.Immutable;
using System.Threading.Tasks;
using Microsoft.CodeAnalysis;
using Microsoft.CodeAnalysis.CSharp;
using Microsoft.CodeAnalysis.Diagnostics;
using Phscezario.Engineering.Analyzers;
using Xunit;

namespace Phscezario.Engineering.Analyzers.Tests;

public sealed class ExpressionBodyNewLineAnalyzerTests
{
    private const string DiagnosticId = "PHSE0001";

    [Fact]
    public async Task Method_with_arrow_body_on_same_line_reports_diagnostic()
    {
        const string source = """
            public class Calculator
            {
                public int Double(int value) => value * 2;
            }
            """;

        var diagnostics = await GetAnalyzerDiagnosticsAsync(source);

        var diagnostic = Assert.Single(diagnostics);
        Assert.Equal(DiagnosticId, diagnostic.Id);
    }

    [Fact]
    public async Task Method_with_arrow_body_on_next_line_is_valid()
    {
        const string source = """
            public class Calculator
            {
                public int Double(int value) =>
                    value * 2;
            }
            """;

        var diagnostics = await GetAnalyzerDiagnosticsAsync(source);

        Assert.Empty(diagnostics);
    }

    [Fact]
    public async Task Lambda_with_expression_body_on_same_line_reports_diagnostic()
    {
        const string source = """
            using System;
            using System.Linq;

            public static class Numbers
            {
                public static int[] DoubleAll(int[] values) =>
                    values.Select(value => value * 2).ToArray();
            }
            """;

        var diagnostics = await GetAnalyzerDiagnosticsAsync(source);

        var diagnostic = Assert.Single(diagnostics);
        Assert.Equal(DiagnosticId, diagnostic.Id);
    }

    [Fact]
    public async Task Lambda_with_expression_body_on_next_line_is_valid()
    {
        const string source = """
            using System;
            using System.Linq;

            public static class Numbers
            {
                public static int[] DoubleAll(int[] values) =>
                    values.Select(value =>
                        value * 2).ToArray();
            }
            """;

        var diagnostics = await GetAnalyzerDiagnosticsAsync(source);

        Assert.Empty(diagnostics);
    }

    [Fact]
    public async Task Property_with_arrow_body_on_same_line_reports_diagnostic()
    {
        const string source = """
            public class User
            {
                public string Name { get; } = "Paulo";

                public int NameLength => Name.Length;
            }
            """;

        var diagnostics = await GetAnalyzerDiagnosticsAsync(source);

        var diagnostic = Assert.Single(diagnostics);
        Assert.Equal(DiagnosticId, diagnostic.Id);
    }

    [Fact]
    public async Task Block_bodied_lambda_and_methods_are_not_reported()
    {
        const string source = """
            using System;
            using System.Linq;

            public static class Numbers
            {
                public static int[] DoubleAll(int[] values)
                {
                    return values.Select(value =>
                    {
                        return value * 2;
                    }).ToArray();
                }
            }
            """;

        var diagnostics = await GetAnalyzerDiagnosticsAsync(source);

        Assert.Empty(diagnostics);
    }

    [Fact]
    public async Task Switch_expression_arms_are_not_reported()
    {
        const string source = """
            public static class Labels
            {
                public static string Get(int value)
                {
                    return value switch
                    {
                        1 => "one",
                        _ => "other",
                    };
                }
            }
            """;

        var diagnostics = await GetAnalyzerDiagnosticsAsync(source);

        Assert.Empty(diagnostics);
    }

    private static async Task<ImmutableArray<Diagnostic>> GetAnalyzerDiagnosticsAsync(string source)
    {
        var syntaxTree = CSharpSyntaxTree.ParseText(
            source,
            new CSharpParseOptions(LanguageVersion.Latest));

        var references = new[]
        {
            MetadataReference.CreateFromFile(typeof(object).Assembly.Location),
            MetadataReference.CreateFromFile(typeof(Enumerable).Assembly.Location),
        };

        var compilation = CSharpCompilation.Create(
            "AnalyzerTests",
            new[] { syntaxTree },
            references,
            new CSharpCompilationOptions(OutputKind.DynamicallyLinkedLibrary));

        var analyzers = ImmutableArray.Create<DiagnosticAnalyzer>(new ExpressionBodyNewLineAnalyzer());

        return await compilation
            .WithAnalyzers(analyzers)
            .GetAnalyzerDiagnosticsAsync();
    }
}
