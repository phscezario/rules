using System.Collections.Immutable;
using Microsoft.CodeAnalysis;
using Microsoft.CodeAnalysis.CSharp;
using Microsoft.CodeAnalysis.CSharp.Syntax;
using Microsoft.CodeAnalysis.Diagnostics;

namespace Phscezario.Engineering.Analyzers;

/// <summary>
/// Enforces the personal C# rule: expression-bodied members and expression-bodied lambdas
/// must place the expression on the line following the <c>=&gt;</c> token.
/// </summary>
/// <remarks>
/// Switch expression arms are not affected: they use <c>=&gt;</c> as a switch arm token, not as an
/// expression body. Block-bodied methods and lambdas are unaffected because they use braces.
/// </remarks>
[DiagnosticAnalyzer(LanguageNames.CSharp)]
public sealed class ExpressionBodyNewLineAnalyzer : DiagnosticAnalyzer
{
    public const string DiagnosticId = "PHSE0001";

    private static readonly DiagnosticDescriptor Rule = new(
        DiagnosticId,
        title: "Expression body must start on the next line",
        messageFormat: "Place the expression body on the line after '=>'",
        category: "Formatting",
        defaultSeverity: DiagnosticSeverity.Error,
        isEnabledByDefault: true,
        description: "Expression-bodied members, local functions and lambdas must put the expression on the line following the '=>' token.");

    public override ImmutableArray<DiagnosticDescriptor> SupportedDiagnostics => ImmutableArray.Create(Rule);

    public override void Initialize(AnalysisContext context)
    {
        context.ConfigureGeneratedCodeAnalysis(GeneratedCodeAnalysisFlags.None);
        context.EnableConcurrentExecution();

        context.RegisterSyntaxNodeAction(AnalyzeArrowExpressionClause, SyntaxKind.ArrowExpressionClause);
        context.RegisterSyntaxNodeAction(AnalyzeSimpleLambda, SyntaxKind.SimpleLambdaExpression);
        context.RegisterSyntaxNodeAction(AnalyzeParenthesizedLambda, SyntaxKind.ParenthesizedLambdaExpression);
    }

    private static void AnalyzeArrowExpressionClause(SyntaxNodeAnalysisContext context)
    {
        var clause = (ArrowExpressionClauseSyntax)context.Node;

        ReportIfOnSameLine(context, clause.ArrowToken, clause.Expression);
    }

    private static void AnalyzeSimpleLambda(SyntaxNodeAnalysisContext context)
    {
        var lambda = (SimpleLambdaExpressionSyntax)context.Node;

        if (lambda.ExpressionBody is not null)
        {
            ReportIfOnSameLine(context, lambda.ArrowToken, lambda.ExpressionBody);
        }
    }

    private static void AnalyzeParenthesizedLambda(SyntaxNodeAnalysisContext context)
    {
        var lambda = (ParenthesizedLambdaExpressionSyntax)context.Node;

        if (lambda.ExpressionBody is not null)
        {
            ReportIfOnSameLine(context, lambda.ArrowToken, lambda.ExpressionBody);
        }
    }

    private static void ReportIfOnSameLine(
        SyntaxNodeAnalysisContext context,
        SyntaxToken arrowToken,
        ExpressionSyntax expression)
    {
        var arrowLine = arrowToken.GetLocation().GetLineSpan().EndLinePosition.Line;
        var expressionLine = expression.GetLocation().GetLineSpan().StartLinePosition.Line;

        if (expressionLine <= arrowLine)
        {
            context.ReportDiagnostic(Diagnostic.Create(Rule, expression.GetLocation()));
        }
    }
}
