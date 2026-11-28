
var JLib = {
	callFallback: function(key, data) {
		JLib.mailOTP.getInstance(key).callFallback(data);
	},
	callDestroy:function (key) {
		JLib.mailOTP.getInstance(key).__destroy();
	},
    mailOTP: (function () {
        let instanceMap = {};

        function createInstance(fallback_key) {
            let intervalId = null;
	        let isRunning = false;
	        let countInterval = null;
	        let $elm = null;
	        let $fallback = null;
	        let defaultMsg = "";
            function clearAll($elm, msg, onEnd) {
                try {
                    alert("clearAll")
                    if (intervalId) {
                        alert("clear interval: " + msg)
                        clearInterval(intervalId);
                        intervalId = null;
                    }
                    isRunning = false;
                    $elm.text(msg || "Gửi OTP");
                    $elm = null;
                    countInterval = null;
                } catch (e) {
                    alert("clearAll error:", e);
                }
            }

            function start(elmKey, seconds, StartAction, EndCountDown) {
            	if(typeof(elmKey) == 'function' || typeof(elmKey) == 'object') {
            		$elm = elmKey;
            	} else {
            		$elm = $(elmKey);
            	}
                
                const callbackEndCD = EndCountDown || (() => console.log('end countdown'));
                if (!$elm.length || isRunning) {
                	alert("Vui lòng không gửi yêu cầu liên tục đến hệ thống");
                	return;
                }
                defaultMsg = $elm.text();
                isRunning = true;
                $elm.text(seconds + "s");

                // Đặt callback chờ native gọi lại
                countInterval = (shouldStart) => {
                    alert("countInterval");
                    let remainingTime = seconds;
                    intervalId = setInterval(() => {
                        remainingTime--;
                        if (remainingTime > 0) {
                            $elm.text(remainingTime + "s");
                        } else {
                            clearAll($elm, defaultMsg, callbackEndCD);
                        }
                    }, 1000);
                };

                // Gọi StartAction để native xử lý
                try {
                    StartAction(this);
                    if(intervalId) {
                        clearInterval(intervalId);
                    }
                    countInterval();
                } catch (e) {
                    alert("StartAction error:", e);
                    clearAll($elm, defaultMsg, callbackEndCD);
                }
            }
            
            function __destroy() {
                alert("__destroy");
            	clearAll($elm, defaultMsg, null);
            }

            function fallback(_fallback) {
                if(_fallback && typeof(_fallback) == 'function') {
                	$fallback = _fallback;
                }
            }

            function callFallback(data) {
            	try {
            		if($fallback) {
            			$fallback(this.$objKey, data);
            		} else {
            			alert(" $fallback ko duoc khoi tao: " + this.$objKey)
            		}
				} catch (e) {

					alert("call $fallback loi: " + this.$objKey)
					console.log('Jlib callFallback', e)
				}
            }

            return {
            	$objKey: fallback_key,
                start,
                fallback,
	            callFallback,
                __destroy
            };
        }

        return {
            getInstance: function (fallback_key) {
                alert("getInstance: " + fallback_key)
            	if (!fallback_key || typeof(fallback_key) != 'string' || fallback_key.length < 1) {
            		alert("Khởi tạo thất bại: " + fallback_key);
            		return;
            	};
                if (!instanceMap[fallback_key]) {
	                instanceMap[fallback_key] = createInstance(fallback_key);
	            }
	            return instanceMap[fallback_key];
            }
        };
    })()
};

var JoySdk = function(platform, _listenerArrays = []) {
	var _pl = !platform || platform.toLowerCase();
	var listenData = [];
	var nativeManager = function() {
		this.sendDataToNative = function(jsonObjectData) {
			var dataString = JSON.stringify(jsonObjectData);
			let func = {
				ios: message => 
					window.webkit.messageHandlers.callbackHandler.postMessage(message),
				android: message => 
					Android.sendData(message)
			};
			try {
				if(func[_pl]) {
					func[_pl](dataString);
				} else {
					throw new Error("Platform not supported");
				}
			} catch (e) {
				console.log("Error in sendDataToNatives: " + e);
			}
		};
	
		this.receiverDataFromNative = function() {
			// Implement receiverDataFromNative logic here
		};
	};
	var native = new nativeManager();
	var listenerFunc = function(elmClassOrId, actionType, callback) {
		var addEventListenerToClass = function(className, actionType, callback) {
			var elements = document.getElementsByClassName(className);
			for(var i = 0; i < elements.length; i++) {
				elements[i].addEventListener(actionType, callback);
			}
		};
		var addEventListenerToId = function(id, actionType, callback) {
			var element = document.getElementById(id);
			element.addEventListener(actionType, callback);
		};
		let firstChar = elmClassOrId.charAt(0);
		if(firstChar == ".") {
			addEventListenerToClass(elmClassOrId.slice(1), actionType, callback);
		}
		if(firstChar == "#") {
			addEventListenerToId(elmClassOrId.slice(1), actionType, callback);
		}
	};
	this.send = function(elmClassOrId) {
		var obj = {};
		var actionTypeList = ["submit", "click"];
		actionTypeList.forEach(function(actionType) {
			obj[actionType] = function(dataProcess, beforeHandler) {
				listenerFunc(elmClassOrId, actionType, function(event) {
					event.preventDefault();
					var formObj = this;
					var bodyData = dataProcess(formObj);
					if(beforeHandler) beforeHandler(bodyData);
//					console.log("bodyData123 = ", bodyData);
					native.sendDataToNative(bodyData);
				});
			};
		});
		return obj;
	};
    
    this.sendMailOtp = function(elmClassOrId) {
        var obj = {};
        var actionTypeList = ["submit", "click"];
        actionTypeList.forEach(function(actionType) {
            obj[actionType] = function(dataProcess, beforeHandler) {
                listenerFunc(elmClassOrId, actionType, function(event) {
                    event.preventDefault();
                    var formObj = this;
                    var bodyData = dataProcess(formObj);
                    if(bodyData && typeof(bodyData) == 'object') {
                    	if(beforeHandler && typeof(beforeHandler) == 'function')
                    		beforeHandler(bodyData);
                        let _fallback = bodyData.fallback;
                        if(!_fallback || typeof(_fallback) != 'function') {
                            bodyData.fallback = null;
		                }
		                alert("init jlib: " + bodyData.fallback_key);
	                    JLib.mailOTP.getInstance(bodyData.fallback_key).start(
	                        elmClassOrId,
	                        60,
	                        function(_jlibObj){
	                        	_jlibObj.fallback(_fallback);
	                            native.sendDataToNative(bodyData);
	                         },
	                        function(){ console.log("End countdown")}
	                    );
                    }
                    
                });
            };
        });
        return obj;
    };
	this.sendToNative = function(bodyData) {
		native.sendDataToNative(bodyData);
	};
	if(_listenerArrays && _listenerArrays.length > 0) {
		for(var opt in _listenerArrays) {
			let actionType = _listenerArrays[opt].type || "submit";
			let emlId = _listenerArrays[opt].emlId;
			let inpData = _listenerArrays[opt].inputData;
			let elmObject = document.getElementById(emlId);
			let beforeHandler = _listenerArrays[opt].beforeHandler;
			listenData[emlId] = {
				actionType: actionType,
				elmObject: elmObject,
				inpData: inpData,
				emlId: emlId,
				beforeHandler: beforeHandler,
				callbackData: function(formObj){
					console.log("callbackData = ", formObj);
					var bodyData = this.inpData(formObj);
					if(beforeHandler) beforeHandler(bodyData);
					console.log("bodyData = ", bodyData);
					native.sendDataToNative(bodyData);
				}
			};
			try {
				if(elmObject) {
					if(actionType == "submit") {
						elmObject.addEventListener(actionType, function(event) {
							event.preventDefault();
							listenData[emlId].callbackData(this);
						});
					} else if(actionType == "click") {
						elmObject.addEventListener(actionType, function(event) {
							listenData[emlId].callbackData(this);
						});
					} else {
						console.log("Action khong ton tai");
					}
				} else {
					console.log("object khong ton tai");
				}
				
			} catch (e) {
				console.log("Error in addEventListener: " + emlId, e);
			}
		}
	}
}


