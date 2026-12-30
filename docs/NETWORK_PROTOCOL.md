# Multiplayer Protocol

## Goals

The protocol describes logical game messages independently from any socket library or game engine. Godot will initially provide the client-side transport adapter. A future Rust service must be able to exchange the same logical messages.

## Initial session target

- Small co-op sessions: 2–4 players.
- Host-authoritative shared state.
- Clients submit commands/intents; the authority validates and resolves them.
- Solo mode uses the same application rules locally.
- The initial implementation may use a simple reliable transport. The transport must not define game rules.

## Message envelope

Every logical message uses a versioned envelope. The first prototype may encode it as JSON for inspection and ease of debugging.

```json
{
  "protocol_version": 1,
  "message_id": "msg_01JEXAMPLE",
  "kind": "battle.action.submit",
  "sender_id": "player_01",
  "sequence": 12,
  "session_id": "session_01",
  "payload": {
    "battle_id": "battle_01",
    "actor_creature_id": "creature_instance_01",
    "action_id": "move.gentle_sprout",
    "target_id": "creature_instance_02"
  }
}
```

The identifiers above are illustrative. A real implementation must generate collision-resistant IDs and validate every field.

## Message rules

- `protocol_version` is required. Incompatible major versions must be rejected with a clear error.
- `message_id` is unique per message and supports deduplication.
- `kind` identifies a documented command, event, or response.
- `sender_id` is assigned by the session authority; clients cannot impersonate another player.
- `sequence` is monotonically increasing per sender/session stream.
- `session_id` binds the message to one active session.
- `payload` is validated against the schema for its message kind.

## Command and event flow

1. A client sends an intent, such as selecting a move.
2. The authority verifies session membership, turn ownership, action legality, and rate limits.
3. The authority applies the game rules and advances canonical state.
4. The authority broadcasts the accepted result/event with an authoritative sequence or revision.
5. Clients update their local presentation from the accepted event/state.

A client must never decide authoritative damage, encounter results, recruitment success, item quantities, or quest completion.

## First message families

| Family | Example kinds | Purpose |
| --- | --- | --- |
| Session | `session.join`, `session.leave`, `session.ready` | Membership and readiness |
| World | `world.command`, `world.event`, `world.snapshot` | Exploration and shared state |
| Battle | `battle.action.submit`, `battle.action.resolved`, `battle.state` | Turn-based battles |
| Collection | `collection.recruit.request`, `collection.updated` | Player-owned creature collection |
| Profile | `profile.snapshot`, `profile.save.result` | Personal progression |
| Errors | `error.rejected`, `protocol.version_mismatch` | Explicit failure handling |

This table is a naming proposal, not a complete implemented protocol. Message-specific schemas must be added before the corresponding feature is networked.

## Reliability and authority

- Use reliable ordered delivery for session, battle, inventory, and progression commands.
- If real-time movement later needs unreliable updates, keep those updates separate from persistent state-changing commands.
- Reject duplicate command IDs or already-consumed sequence numbers.
- Include a state revision on authoritative snapshots/events.
- Define reconnect and resynchronization behavior before public multiplayer testing.
- Never put authentication secrets or reconnect tokens in logs.

## Evolution

Keep message schemas versioned. Add optional fields compatibly where possible. For breaking changes, increment the protocol major version and document the migration/rejection behavior. JSON is the initial wire representation, not a permanent requirement; a binary encoding may be introduced later without changing the logical message model.
