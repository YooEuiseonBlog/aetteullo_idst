// constants.dart
// const String BASE_URL = "http://nevon1.co.kr:8081";
const String BASE_URL = 'http://aetteullo.com:8081';
// const String BASE_URL = "http://112.171.39.177:8080";
// const String BASE_URL = "https://10.0.2.2:8080";
// const String BASE_URL = "http://192.168.0.13:8080";
// const String BASE_URL = "https://192.168.0.13:8080";
// const String BASE_URL = "https://localhost:8080";
// const String BASE_URL = "https://aetteullo.com";
const String API_BASE_URL = "$BASE_URL/api";

// WebSocket 연결용 (STOMP 없이 순수 WS 핸들러 /ws 엔드포인트)
// String WS_SCHEME = API_BASE_URL.replaceFirst('http', 'ws');
String WS_SCHEME = API_BASE_URL.replaceFirst('https', 'wss');
String WS_URL = "$WS_SCHEME/ws"; // ⇒ "ws://10.0.2.2:8080/ws"

const String AUTO_LOGIN = 'AUTO_LOGIN_IDST';
const String SESSION_TOKEN = 'SESSION_TOKEN_IDST';

// po topic
const String IDST_PO_STAT_TOPIC = 'IDST_PO_STAT_TOPIC';
const String IDST_RES_DELI_STAT_TOPIC = 'IDST_RES_DELI_STAT_TOPIC';

// so topic
const String IDST_SO_STAT_TOPIC = 'IDST_SO_STAT_TOPIC';
const String IDST_REQ_DELI_STAT_TOPIC = 'IDST_REQ_DELI_STAT_TOPIC';
