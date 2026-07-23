using Hodler.Domain.Shared.Results;
using Hodler.Domain.Users.Models;
using MediatR;

namespace Hodler.Application.Users.Commands.UpdateUserTheme;

public class UpdateUserThemeCommand : IRequest<IResult>
{
    public UserId UserId { get; }
    public AppTheme Theme { get; }

    public UpdateUserThemeCommand(UserId userId, AppTheme theme)
    {
        UserId = userId;
        Theme = theme;
    }
}
