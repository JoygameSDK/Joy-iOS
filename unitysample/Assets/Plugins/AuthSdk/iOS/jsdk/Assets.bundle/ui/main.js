function receiveInitDataFromIOS(data) {
    try {
        console.log("Received Data:", data);
        proccessData(data);
        return JSON.stringify({ status: "success", data: typeof data }); // Trả về JSON hợp lệ
    } catch (e) {
        console.error("Error handling data from iOS:", e);
        return JSON.stringify({ status: "failure", error: e.message });
    }
}
var clearPasswordField = () => {
   $('input[name=password]').val('');
   // $('#frm-register')[0].reset();
   $('.date-placeholder').text($('.date-placeholder').attr('dt-default'));
   return "cleared";
};
function proccessData(data) {
    try {
        console.log('xxxx', data);
        var dataObj = JSON.parse(data);
        if(dataObj.social_show) {
           console.log('social_show', dataObj.social_show);
           for (const [className, value] of Object.entries(dataObj.social_show)) {
              try {
                 socialManager["display"].func(className, value);
              } catch(e) {
                 console.log("data error", e.message);
              }
           }
        }

        if(dataObj.username) {
           $('#frm-login input[name=email]').val(dataObj.username);
           $('#frm-login input[name=username]').val(dataObj.username);
        }
        if(dataObj.showForm && dataObj.showForm.length > 1) {
           $('#form-container-full')[0].classList = `${dataObj.showForm}-active`;
        }
        if(dataObj.translate) {
           //console.log('translate', dataObj.translate);
           //console.log('trans', trans);
           for (const [className, value] of Object.entries(dataObj.translate)) {
              //console.log('className', className);
               if(className == "txt_phonenumber") {
                   console.log("zzz txt_phonenumber 1111");
               }
              for (const keyTrans in trans) {
                 try {
                    if(trans[keyTrans].field.find(item => item == className)) {
                       trans[keyTrans].func(className, value);
                       break;
                    }
                 } catch(e) {
                    console.log("trans error", e.message);
                 }
              }
           }
        }
        if(dataObj.account_switch) {
           accountSwitchToHtml(dataObj.account_switch);
        }
        if(dataObj.welcome_txt_username) {
           applyTextToWelcomeUsername(dataObj.welcome_txt_username, dataObj.welcome_bind);
        }
        if(dataObj.forgot_response) {
            var email = dataObj.forgot_response.email;
            $('#frm-passwordactivate input[name=email]').val(email);
        }
     } catch(e) {
        console.log("data error", e.message);
     }
     hideLoading();
}

var joySdk = new JoySdk("ios", []);


joySdk.send(".btn-send-login").click(function(thisElm) {
   let formLogin = $(thisElm).closest("#frm-login");
   var  data = {
      username: formLogin.find("input[name='email']").val(),
      email: formLogin.find("input[name='email']").val(),
      password: formLogin.find("input[name='password']").val(),
      policy: formLogin.find("input[name='login-policy']").prop('checked')?"on":"",
      action: "login"
   };
   formLogin.find("input[name='password']").val("")
   return data;
});
joySdk.send(".btn-send-register").click(function(thisElm) {
   var formLogin = $("#frm-register");
   var emailElm = formLogin.find("input[name='email']");
   var email = emailElm.val();
    var pwObj = formLogin.find("input[name='password']");
    var repwObj = formLogin.find("input[name='repassword']");
   var data = {
         name: formLogin.find("input[name='name']").val(),
         username: email,
         password: pwObj.val(),
         repassword: repwObj.val(),
         email: email,
         policy: formLogin.find("input[name='register-policy']").prop('checked')?"on":"",
         action: "register"
   };
    //pwObj.val("");
    //repwObj.val("");
   //emailElm.val(email);
   //$('.date-placeholder').text("");
   return data;
});
joySdk.send(".back-to-close-active").click(function(thisElm) {
   return {
      action: "close-form-activate"
   };
});
joySdk.send(".back-to-close-link-account").click(function(thisElm) {
   return {
      action: "close-form-link-account"
   };
});
joySdk.send(".btn-goto-login").click(function(thisElm) {
   return {
      action: "goto-login-page"
   };
});
joySdk.send(".btn-goto-privacy").click(function(thisElm) {
   return {
      action: "goto-privacy-page"
   };
});
$('body').on('click', '.btn-goto-privacy', function() {
    joySdk.sendToNative({
        action: "goto-privacy-page"
     });
});
joySdk.send(".btn-send-acitivate").click(function(thisElm) {
   var frm = $("#frm-phoneactivate");
   var data = {
      phonenumber: frm.find("input[name='phone']").val(),
      phone_otp: frm.find("input[name='phone_otp']").val(),
      action: "send-activate-phone-otp"
   };
   return data;
});
joySdk.send(".btn-request-password").click(function(thisElm) {
   var formLogin = $("#frm-forgot");
   var emailElm = formLogin.find("input[name='email']");
   var data = {
      username: emailElm.val(),
      email: emailElm.val(),
      action: "request-password"
   };
    emailElm.val("");
   return data;
});
joySdk.send(".btn-request-verify-password").click(function(thisElm) {
   alert("click thanh cong");
   var frm = $("#frm-passwordactivate");
   var pwELM = frm.find("input.txt_data_input");
   var otpElm = frm.find("input.txt_otp_input");
   var data = {
      password: pwELM.val(),
      email_otp: otpElm.val(),
      email: frm.find("input[name=email]").val(),
      data_attr: "password",
      action: "request-password-verify"
   };
    pwELM.val("");
    otpElm.val("");
   // frm.reset();
   // console.log("data1", data);
   return data;
});

var allowSendPhoneOtp = true;
function otpCountdown(seconds) {
    var remainingTime = seconds;
    $(".btn-phone-otp").text(remainingTime + "s");
    allowSendPhoneOtp = false;
    var interval = setInterval(() => {
        remainingTime--;
        if (remainingTime > 0) {
            $(".btn-phone-otp").text(remainingTime + "s");
        } else {
            clearInterval(interval);
            $(".btn-phone-otp").text("Gửi OTP");
            allowSendPhoneOtp = true;
        }
    }, 1000);
}
joySdk.sendMailOtp(".btn-send-acitivate-otp").click(function(thisElm) {
   // if(!allowSendPhoneOtp) return {"action": "none"};
   var frm = $("#frm-phoneactivate");
   var phonenumber = frm.find("input[name='phone']").val();
   if (!phonenumber || phonenumber.length < 9) {
     alert("Số điện thoại không hợp lệ");
     // return;
   }
   var data = {
        phonenumber: frm.find("input[name='phone']").val(),
        action: "send-phone-otp",
       fallback_key: "active-account",
        fallback: function (key, jsonString) {
            var jsonObj = JSON.parse(jsonString);
            if(jsonObj) {
                var msg = jsonObj.msg;
                var code = jsonObj.code;
                if(!code || code == 0) {
                    //reset
                    JLib.callDestroy(key)
                }
            }
        }
   };
   return data;
});
joySdk.sendMailOtp(".btn_request_email_otp").click(function(thisElm) {
   // if(!allowSendPhoneOtp) return;
    var frm = $("#frm-passwordactivate");
    var data = {
         email: frm.find("input[name='email']").val(),
         action: "send-request-email-otp",
        fallback_key: "forgot-account-email",
        fallback: function (key, jsonString) {
            alert("forgot: " + jsonString)
            var jsonObj = JSON.parse(jsonString);
            if(jsonObj) {
                var msg = jsonObj.msg;
                var code = jsonObj.code;
                if(!code || code == 0) {
                    //reset
                    JLib.callDestroy(key)
                }
            }
        }
    };
   return data;
});

joySdk.send(".btn-social-login").click(function(thisElm) {
   var network = $(thisElm).attr("network");
   var data = {
      action: network
   };
   return data;
});
joySdk.send(".btn-link-to-mail").click(function(thisElm) {
   var data = {
      action: "goto-link-account"
   };
   return data;
});
joySdk.send(".btn-request-link-account").click(function(thisElm) {
   var formLogin = $("#frm-link");
   var emailElm = formLogin.find("input[name='email']");
   var email = emailElm.val();
   var data = {
      name: formLogin.find("input[name='name']").val(),
      username: email,
      password: formLogin.find("input[name='password']").val(),
      email: email,
      repassword: formLogin.find("input[name='repassword']").val(),
      policy: formLogin.find("input[name='link-policy']").prop('checked')?"on":"",
      action: "link-account"
   };
   formLogin[0].reset();
   emailElm.val(email);
   $('.date-placeholder').text("");
   return data;
});

joySdk.send(".btn-goto-switch-page").click(function(thisElm) {
   return {
      action: "goto-switch-page"
   };
});

joySdk.send(".btn-request-switch-account").click(function(thisElm) {
   var formLogin = $("#frm-switch");
   var data = {
      userid: formLogin.find("select[name='userid']").val(),
      action: "switch-account"
   };
   return data;
} );
joySdk.send(".btn-goto-game").click(function(thisElm) {
   return {
      action: "goto-game"
   };
});


function showSelect(id) {
        
    var dropdown = document.getElementById(id);
    var current = document.getElementById('selectAcc');
    current.classList.toggle('active');
    if (dropdown.style.display === "none" || dropdown.style.display === "") {
        dropdown.style.display = "block";
    } else {
        dropdown.style.display = "none";
    }
}

$('#selectAcc').on('click', '.dropdownIt .cls-user', function() {
    var dataUser = $(this).parent().attr('data-user');
    $('.ish__select').val(dataUser);
    $('#dropdownSelect').hide();
});
$('#selectAcc').on('click', '.dropdownIt .removeItem', function() {
    var dataUser = $(this).parent().attr('data-user');
    var data = {
         userid: dataUser,
         action: "remove-user-token"
      };
   joySdk.sendToNative(data);
});
var native = 'android';
var sendDataToAndroidNative = function(data) {
    try {
       Android.sendData(JSON.stringify(data));
    } catch (e) {
       hideLoading();
    }
 }
var sendDataToNative = function(data) {
    try {
        switch (native) {
            case 'android':
                sendDataToAndroidNative(data);
                break;
            default:
                break;
        }
    } catch (e) {
        console.log(e);
    }
};
var accountSwitchToHtml = function(account_switch_string) {
    try {
        var selectElement = $("#ish__select");
        selectElement.html("");
        var dropdownContainer = $(".dropdownIt").parent();
        dropdownContainer.html("");
        var account_switch = account_switch_string;
        if (!account_switch || account_switch.length === 0) {
            console.log("Không có dữ liệu để cập nhật");
            return;
        }
        const account_switch_rs = account_switch;//account_switch.reverse(); 
        $.each(account_switch_rs, function (index, account) {
            var option = '<option value="' + account.userid + '">' + account.username + '</option>';
            selectElement.append(option);
        });
        $.each(account_switch_rs, function (index, account) {
            selectElement.append('<option value="' + account.userid + '">' + account.username + '</option>');
            
            var dropdownHtml =
                '<div class="dropdownIt" data-user="' + account.userid + '">' +
                    '<div class="cls-user">' + account.username + '</div>' +
                    '<span class="removeItem"></span>' +
                '</div>';
            dropdownContainer.append(dropdownHtml);
        });
      //   return JSON.stringify({ status: "success1", data: "ok" });
    } catch (e) {
        console.log(e);
      //   return JSON.stringify({ status: "success1", data: e.message });
    }
}
var applyTextToWelcomeUsername = function(username, bind) {
    $(".d_txt_username").text(username);
    $('#frm-welcome').removeClass("is-guess");
    if(bind && bind == "ok") {
        $('#frm-welcome').addClass("is-guess");
    }
}
var removeUserToken = function(userid) {
    var data = {
        userid: userid,
        action: "remove-user-token"
    };
   showLoading();
   sendDataToNative(data);
}
var sendGotoSwitchAccount = function() {
    var data = {
        action: "goto-switch-account"
    };
    showLoading();
    sendDataToNative(data);
}

var allowSendPhoneOtp = true;
function otpCountdown(seconds) {
    var remainingTime = seconds;
    $(".btn-phone-otp").text(remainingTime + "s");
    allowSendPhoneOtp = false;
    var interval = setInterval(() => {
        remainingTime--;
        if (remainingTime > 0) {
            $(".btn-phone-otp").text(remainingTime + "s");
        } else {
            clearInterval(interval);
            $(".btn-phone-otp").text("Gửi OTP");
            allowSendPhoneOtp = true;
        }
    }, 1000);
}

// function sendPhoneOtp() {
//     if(!allowSendPhoneOtp) return;
//     var frm = $("#frm-phoneactivate");
//     var data = {
//          phonenumber: frm.find("input[name='phone']").val(),
//          action: "send-phone-otp"
//     };
//     showLoading();
//     sendData2Android(data);
//     clearPasswordField();
// }
// $('body').on('click', '.btn_request_otp', function() {
//    var frm = $(this).parents(".activation-form");
//    var data = {
//      data_input: frm.find("input.txt_data_input").val(),
//      data_attr: frm.attr("data-attr"),
//      action: "request-activation-otp"
//    };
//    showLoading();
//    sendData2Android(data);
//    clearPasswordField();
// });

var inputs = document.getElementsByTagName('input');
for (var i = 0; i < inputs.length; i++) {
    inputs[i].setAttribute('autocorrect', 'off');
    inputs[i].setAttribute('autocomplete', 'off');
    inputs[i].setAttribute('spellcheck', 'false');
}

var forgotPasswordOtpCoundown = function() {
    JLib.callDestroy("forgot-account-email");
    JLib.mailOTP.getInstance("forgot-account-email").start(
        ".btn_request_email_otp",
        60,
       function(_jlibObj){
           alert("forgotPasswordOtpCoundown 456");
        },
        function(){ console.log("End countdown")}
    );
}

var registerFormReset = function() {
    try {
        alert("registerFormReset");
        $("input[name='password']").val("");
        $("input[name='repassword']").val("");
        $("input[name='email']").val("");
        $("input[name='name']").val("");
    } catch(e) {}
    
}
var clearPasswordForm = function() {
    try {
        alert("clearPasswordForm");
        $("input[name='password']").val("");
        $("input[name='repassword']").val("");
    } catch(e) {}
    
}
