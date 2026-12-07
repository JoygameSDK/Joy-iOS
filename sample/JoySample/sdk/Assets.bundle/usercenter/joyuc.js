(function () {
  'use strict';
  if (window.JoyUC && window.JoyUC.__v === 1) return;

  var VERSION = 1;
  var TIMEOUT_MS = 15000;
  var NO_TIMEOUT = { dialog: true, share: true };
  var seq = 0;
  var pending = {};
  var listeners = {};

  function channel() {
    var w = window.webkit;
    if (w && w.messageHandlers && w.messageHandlers.joyUC) return w.messageHandlers.joyUC;
    if (window.joyUC && typeof window.joyUC.postMessage === 'function') return window.joyUC;
    return null;
  }

  function error(code, message) {
    return { code: code, message: message || code };
  }

  function emit(name, data) {
    (listeners[name] || []).slice().forEach(function (fn) {
      try { fn(data); } catch (e) { if (window.console) console.error('[JoyUC]', name, e); }
    });
  }

  var JoyUC = {
    __v: VERSION,
    state: null,
    get isNative() { return channel() !== null; },

    call: function (action, params) {
      return new Promise(function (resolve, reject) {
        var ch = channel();
        if (!ch) { reject(error('unavailable', 'not running inside JoySDK')); return; }
        var id = 'r' + (++seq);
        var entry = { resolve: resolve, reject: reject, timer: null };
        if (!NO_TIMEOUT[action]) {
          entry.timer = setTimeout(function () {
            delete pending[id];
            reject(error('timeout'));
          }, TIMEOUT_MS);
        }
        pending[id] = entry;
        try {
          ch.postMessage(JSON.stringify({ v: VERSION, id: id, action: action, params: params || {} }));
        } catch (e) {
          clearTimeout(entry.timer);
          delete pending[id];
          reject(error('internal', String(e)));
        }
      });
    },

    on: function (name, fn) {
      (listeners[name] = listeners[name] || []).push(fn);
      if (name === 'render' && JoyUC.state) fn(JoyUC.state);
    },

    off: function (name, fn) {
      listeners[name] = (listeners[name] || []).filter(function (f) { return f !== fn; });
    },

    applyTranslate: function (root) {
      var t = (JoyUC.state && JoyUC.state.translate) || {};
      var scope = root || document;
      Array.prototype.forEach.call(scope.querySelectorAll('.trans'), function (el) {
        for (var i = 0; i < el.classList.length; i++) {
          var key = el.classList[i];
          if (key !== 'trans' && typeof t[key] === 'string' && t[key]) { el.textContent = t[key]; return; }
        }
      });
      Array.prototype.forEach.call(scope.querySelectorAll('[data-trans-placeholder]'), function (el) {
        var v = t[el.getAttribute('data-trans-placeholder')];
        if (typeof v === 'string' && v) el.setAttribute('placeholder', v);
      });
    },

    render: function (payload) {
      JoyUC.state = payload || {};
      if (JoyUC.state.lang) document.documentElement.lang = JoyUC.state.lang;
      JoyUC.applyTranslate();
      emit('render', JoyUC.state);
    },

    onResult: function (id, res) {
      var entry = pending[id];
      if (!entry) return;
      delete pending[id];
      clearTimeout(entry.timer);
      if (res && res.ok) entry.resolve(res.data || {});
      else entry.reject((res && res.error) || error('internal'));
    },

    onEvent: function (name, data) {
      emit(name, data || {});
    }
  };

  window.JoyUC = JoyUC;
})();
