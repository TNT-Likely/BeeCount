/// Shared host/URL classification for local network & tunnel AI endpoints
/// (LM Studio, Ollama, vLLM, Tailscale/LM Link, mDNS `.local`).
bool isLocalNetworkUrl(String baseUrl) {
  final uri = Uri.tryParse(baseUrl.trim());
  if (uri == null) return false;
  if (uri.port == 1234) return true;
  final host = uri.host.toLowerCase();
  if (host.isEmpty) return false;
  if (host == 'localhost' ||
      host == '127.0.0.1' ||
      host == '::1' ||
      host.endsWith('.local') ||
      host.endsWith('.ts.net')) {
    return true;
  }
  if (host.startsWith('192.168.') || host.startsWith('10.')) {
    return true;
  }
  final parts = host.split('.');
  if (parts.length == 4 && parts[0] == '172') {
    final second = int.tryParse(parts[1]);
    if (second != null && second >= 16 && second <= 31) {
      return true;
    }
  }
  return false;
}
