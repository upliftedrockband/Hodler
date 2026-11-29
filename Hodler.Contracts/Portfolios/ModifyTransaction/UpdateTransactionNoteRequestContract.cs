namespace Hodler.Contracts.Portfolios.ModifyTransaction;

/// <summary>
/// Request body for updating a transaction note. A null or empty note clears it.
/// </summary>
public record UpdateTransactionNoteRequestContract(string? Note);
