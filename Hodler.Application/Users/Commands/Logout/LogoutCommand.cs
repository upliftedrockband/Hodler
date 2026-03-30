using Hodler.Domain.Users.Models;
using Hodler.Domain.Users.Ports;
using MediatR;
using Microsoft.Extensions.DependencyInjection;

namespace Hodler.Application.Users.Commands.Logout;

public class LogoutCommand : IRequest<bool>
{
    public required string RefreshToken { get; init; }
    public required UserId UserId { get; init; }
}

public class LogoutCommandHandler : IRequestHandler<LogoutCommand, bool>
{
    private readonly IServiceProvider _serviceProvider;

    public LogoutCommandHandler(IServiceProvider serviceProvider)
    {
        _serviceProvider = serviceProvider;
    }

    public async Task<bool> Handle(LogoutCommand request, CancellationToken cancellationToken)
    {
        var userRepository = _serviceProvider.GetRequiredService<IUserRepository>();
        return await userRepository.DeleteRefreshTokenAsync(request.RefreshToken, request.UserId, cancellationToken);
    }
}
