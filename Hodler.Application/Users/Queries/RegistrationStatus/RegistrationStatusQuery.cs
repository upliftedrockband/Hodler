using Hodler.Application.Shared.Queries;
using Hodler.Application.Users.Services;
using MediatR;
using Microsoft.Extensions.Logging;
using DomainRegistrationStatus = Hodler.Domain.Users.Models.RegistrationStatus;

namespace Hodler.Application.Users.Queries.RegistrationStatus;

/// <summary>Whether the instance currently accepts new accounts.</summary>
public sealed class RegistrationStatusQuery : IRequest<DomainRegistrationStatus>;

public class RegistrationStatusQueryHandler(
    IRegistrationStatusProvider registrationStatusProvider,
    ILogger<RegistrationStatusQueryHandler> logger
) : QueryHandler<RegistrationStatusQuery, DomainRegistrationStatus>(logger)
{
    protected override Task<DomainRegistrationStatus> HandleQueryAsync(
        RegistrationStatusQuery request,
        CancellationToken cancellationToken
    ) => registrationStatusProvider.GetAsync(cancellationToken);
}
