/// Turns off Riverpod's automatic retry for catalog providers. The HTTP
/// client already retries GETs on transport errors (RetryInterceptor), and
/// the screens offer Retry, so a failure is shown straight away.
Duration? noRetry(int retryCount, Object error) => null;
