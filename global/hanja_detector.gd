class_name HanjaDetector extends Node

const HANDWRITE_API = "https://hw.dict.naver.com/hanja/recognize"

signal detect_completed(hanjas: Array[Hanja])

## 인자 [code]arr[/code]는 [Vector2] 2차원 배열임.
## 자세한 정보는 [method _request_with_callback]
func detect_array(arr: Array) -> Error: # 파라미터 arr: Array[Array[Vector2]]
	return _request_with_callback(arr, func(result, response_code, _headers, body):
		if result or response_code != 200:
			push_error("네이버 한자사전 한자 인식 API 호출 중 오류 발생(코드: %d, 결과 코드: %d)" % [response_code, result])
			detect_completed.emit([])
			return
		var parsed = JSON.parse_string(body.get_string_from_utf8())
		var hanja_list = Hanja.from_string_multiple(parsed['content'])
		detect_completed.emit(hanja_list)
	)


## [b]내부 용도[/b]\n
## 네이버 API를 활용해 내부 폰트에 따라 한자를 해석한다.
## [HTTPRequest]의 request_completed 인자 형식으로 callback에 인수를 전달한다.
## [code]arr[/code]은 획의 배열이다. 획은 선의 위치를 담은 Vector2 배열이다.
func _request_with_callback(arr: Array, callback: Callable) -> Error:
	var result_string: String = "=R " + str(len(arr)) + '\n'
	for wheak in arr:
		result_string += "=S " + str(len(wheak)) + '\n'

		var point_list: PackedStringArray = []
		for pos in wheak:
			point_list.append(str(int(pos.x)))
			point_list.append(str(int(pos.y)))

		result_string += ' '.join(point_list) + '\n'

	result_string = result_string.strip_edges()

	var hrequest = HTTPRequest.new()
	add_child(hrequest)

	hrequest.request_completed.connect(callback)

	var error = hrequest.request(HANDWRITE_API + "?dicType=hanja&auto=1&type=1&charset=8&ReqNum=%s&InputStr=%s" % [str(int(Time.get_unix_time_from_system())), result_string.uri_encode()])
	if error: # error != OK
		hrequest.queue_free()
		return error

	return Error.OK
