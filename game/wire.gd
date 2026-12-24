class_name Wire extends Node
# The cable between game and server: two message kinds, one that always arrives and one that is only quick. Used by both programs.
const PORT := 24650
const PROTO := 5
signal msg(from: int, k: String, a: Array, sure: bool)
var peer: ENetMultiplayerPeer
func _init() -> void:
	name = "Wire"
	process_mode = PROCESS_MODE_ALWAYS
@rpc("any_peer", "call_remote", "reliable", 1)
func r(k: String, a: Array) -> void:
	msg.emit(multiplayer.get_remote_sender_id(), k, a, true)
@rpc("any_peer", "call_remote", "unreliable", 2)
func u(k: String, a: Array) -> void:
	msg.emit(multiplayer.get_remote_sender_id(), k, a, false)
func listen(port: int, most: int, only := "") -> Error:
	peer = ENetMultiplayerPeer.new()
	if only != "":
		peer.set_bind_ip(only)
	var e := peer.create_server(port, most, 3)
	if e != OK:
		return e
	var c := Crypto.new()  # a new key each start; it keeps passwords and chat unreadable on the way
	var key := c.generate_rsa(2048)
	e = peer.host.dtls_server_setup(TLSOptions.server(key, c.generate_self_signed_certificate(key, "CN=ashenrealms,O=Ashen Realms,C=GB")))
	if e != OK:
		return e
	(multiplayer as SceneMultiplayer).server_relay = false
	multiplayer.multiplayer_peer = peer
	return OK
func join(addr: String, port: int) -> Error:
	peer = ENetMultiplayerPeer.new()
	var e := peer.create_client(addr, port, 3)
	if e != OK:
		return e
	e = peer.host.dtls_client_setup("ashenrealms", TLSOptions.client_unsafe())
	if e != OK:
		return e
	multiplayer.multiplayer_peer = peer
	return OK
func _ready() -> void:
	multiplayer.peer_connected.connect(func(id: int) -> void:  # a slow computer may stand still for several seconds while it loads; do not cut it off
		var p := peer.get_peer(id) if peer else null
		if p: p.set_timeout(32, 15000, 25000))
func drop() -> void:
	if peer:
		peer.close()
	peer = null
	multiplayer.multiplayer_peer = null
func up() -> bool:
	return peer != null and peer.get_connection_status() == MultiplayerPeer.CONNECTION_CONNECTED
func send(to: int, k: String, a: Array, sure := true) -> void:
	if not up() or to not in multiplayer.get_peers():
		return
	if sure:
		r.rpc_id(to, k, a)
	else:
		u.rpc_id(to, k, a)
static func pack(v: Variant) -> PackedByteArray:
	return var_to_bytes(v).compress(FileAccess.COMPRESSION_DEFLATE)
static func unpack(b: Variant) -> Variant:  # null when it is damaged or absurdly large
	if not b is PackedByteArray or b.is_empty() or b.size() > 2000000:
		return null
	var o: PackedByteArray = b.decompress_dynamic(12000000, FileAccess.COMPRESSION_DEFLATE)
	return bytes_to_var(o) if o.size() > 0 else null
