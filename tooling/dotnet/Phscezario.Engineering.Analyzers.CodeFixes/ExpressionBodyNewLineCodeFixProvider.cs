using System.Collections.Immutable;
using System.Composition;
using System.Linq;
using System.Threading;
using System.Threading.Tasks;
using Microsoft.CodeAnalysis;
using Microsoft.CodeAnalysis.CodeActions;
using Microsoft.CodeAnalysis.CodeFixes;
using Microsoft.CodeAnalysis.CSharp;
using Microsoft.CodeAnalysis.CSharp.Syntax;
using Microsoft.CodeAnalysis.Formatting;

namespace Phscezario.Engineering.Analyzers.CodeFixes;

/// <summary>
/// Code fix for <c>PHSE0001</c>: moves the expression body to the line after <c>=&gt;</c>.
/// </summary>
[ExportCodeFixProvider(LanguageNames.CSharp, Name = nameof(ExpressionBodyNewLineCodeFixProvider)), Shared]
public sealed class ExpressionBodyNewLineCodeFixProvider : CodeFixProvider
{
    private const string Title = "Move expression body to the next line";

    public override ImmutableArray<string> FixableDiagnosticIds => ImmutableArray.Create("PHSE0001");

    public override FixAllProvider GetFixAllProvider() => WellKnownFixAllProviders.BatchFixer;

    public override async Task RegisterCodeFixesAsync(CodeFixContext context)
    {
        var root = await context.Document.GetSyntaxRootAsync(context.CancellationToken).ConfigureAwait(false);

        if (root is null)
        {
            return;
        }

        var diagnostic = context.Diagnostics.First();
        var node = root.FindNode(diagnostic.Location.SourceSpan);

        if (node is not ExpressionSyntax expression)
        {
            return;
        }

        context.RegisterCodeFix(
            CodeAction.Create(
                Title,
                cancellationToken => MoveToNextLineAsync(context.Document, expression, cancellationToken),
                equivalenceKey: Title),
            diagnostic);
    }

    private static async Task<Document> MoveToNextLineAsync(
        Document document,
        ExpressionSyntax expression,
        CancellationToken cancellationToken)
    {
        var root = await document.GetSyntaxRootAsync(cancellationToken).ConfigureAwait(false);

        if (root is null)
        {
            return document;
        }

        var parent = expression.Parent;

        if (parent is ArrowExpressionClauseSyntax clause)
        {
            var updatedClause = clause
                .WithArrowToken(clause.ArrowToken.WithTrailingTrivia(SyntaxFactory.ElasticLineFeed))
                .WithExpression(expression.WithLeadingTrivia())
                .WithAdditionalAnnotations(Formatter.Annotation);

            return document.WithSyntaxRoot(root.ReplaceNode(clause, updatedClause));
        }

        if (parent is SimpleLambdaExpressionSyntax simpleLambda)
        {
            var updatedLambda = simpleLambda
                .WithArrowToken(simpleLambda.ArrowToken.WithTrailingTrivia(SyntaxFactory.ElasticLineFeed))
                .WithExpressionBody(expression.WithLeadingTrivia())
                .WithAdditionalAnnotations(Formatter.Annotation);

            return document.WithSyntaxRoot(root.ReplaceNode(simpleLambda, updatedLambda));
        }

        if (parent is ParenthesizedLambdaExpressionSyntax parenthesizedLambda)
        {
            var updatedLambda = parenthesizedLambda
                .WithArrowToken(parenthesizedLambda.ArrowToken.WithTrailingTrivia(SyntaxFactory.ElasticLineFeed))
                .WithExpressionBody(expression.WithLeadingTrivia())
                .WithAdditionalAnnotations(Formatter.Annotation);

            return document.WithSyntaxRoot(root.ReplaceNode(parenthesizedLambda, updatedLambda));
        }

        return document;
    }
}
