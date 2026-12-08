@tool
extends ActionLeaf
## Action Leaf for making an Attack

## The Attack Action to Make
@export var npc_action: NPC_Action

## Called every tick
func tick(actor: Node, _blackboard: Blackboard) -> int:
	if not actor:
		return FAILURE
	
	npc_action.execute(0)
	
	return SUCCESS
