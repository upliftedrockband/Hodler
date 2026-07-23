using Hodler.Domain.Shared.Results;
using Hodler.Domain.Users.Models;
using MediatR;

namespace Hodler.Application.Users.Commands.UpdateUserLanguage;

public class UpdateUserLanguageCommand(UserId userId, string language) : IRequest<IResult>
{
    public UserId UserId { get; } = userId;
    public string Language { get; } = language;
}
