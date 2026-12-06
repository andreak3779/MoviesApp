using System.ComponentModel.DataAnnotations;

namespace MoviesApi.DTOs;

/// <summary>
/// Body of a create or update on a lookup (film genre, media type or format).
///
/// Writes bind this and not the entity. Bound to the entity, a request could also fill in its
/// navigation collections, and a movie nested in one of them was saved into whichever user's
/// library its <c>OwnerId</c> named. A lookup row has a name and a description and nothing else.
/// </summary>
public class LookupWriteDto
{
    [Required]
    [StringLength(50)]
    public string Name { get; set; } = string.Empty;

    [StringLength(200)]
    public string? Description { get; set; }
}
