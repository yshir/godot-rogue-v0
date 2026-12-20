extends CanvasLayer

const MAX_MESSAGES := 3

var messages: Array[String] = []

func update_status(hp: int, max_hp: int, depth: int) -> void:
	$StatusLabel.text = "B%dF HP %d/%d" % [depth, hp, max_hp]
	
func add_message(text: String) -> void:
	messages.append(text)
	if messages.size() > MAX_MESSAGES:
		messages.pop_front()
	$MessageLog.text = "\n".join(messages)
