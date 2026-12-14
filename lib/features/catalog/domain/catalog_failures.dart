import '../../../core/network/api_exception.dart';

/// A `404` from product, related or shop detail: the item doesn't exist,
/// isn't published, or its shop isn't approved. Shown as "no longer
/// available" (FR-011).
class CatalogNotFound extends ApiException {
  const CatalogNotFound()
      : super(
          kind: ApiErrorKind.unknown,
          statusCode: 404,
          message: 'This is no longer available.',
        );
}
