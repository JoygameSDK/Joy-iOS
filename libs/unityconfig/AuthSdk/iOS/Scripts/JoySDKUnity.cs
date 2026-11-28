using System;
using System.Runtime.InteropServices;
using UnityEngine;


namespace Platformer
{

    public class JoySDKUnity : MonoBehaviour
    {
        [Serializable]
        public class JoyMessage
        {
            public string type;
            public int code;
            public JoyData data;
        }

        [Serializable]
        public class JoyData
        {
            public string userid;
            public string username;
            public string name;
            public string accesstoken;
            public string status;
            public string message;
            public string productId;
            public string orderId;
            public bool open;
            public int pageType;
        }

        public event Action<JoyMessage> MessageReceived;

        [DllImport("__Internal")] private static extern void __JoyBridgeInit(string gameObjectName, string callbackMethodName);
        [DllImport("__Internal")] private static extern void __JoyInitSdk();
        [DllImport("__Internal")] private static extern void __JoyShowSignIn();
        [DllImport("__Internal")] private static extern void __JoyLogout();
        [DllImport("__Internal")] private static extern void __JoyDeleteAccount();
        [DllImport("__Internal")] private static extern int __JoyIsSub();
        [DllImport("__Internal")] private static extern void __JoyPayment(string productId, string orderId, string productName, string amount, string serverId, string roleId, string extraInfo);
        [DllImport("__Internal")] private static extern void __JoyMaintenance();
        [DllImport("__Internal")] private static extern void __JoyFoneVerify();
        [DllImport("__Internal")] private static extern void __JoyToPage(int pageType);
        [DllImport("__Internal")] private static extern void __JoyTrackingCreateRole(string roleId);
        [DllImport("__Internal")] private static extern void __JoyTrackingTutorialCompleted();
        [DllImport("__Internal")] private static extern void __JoyTrackingPaid(int paidType);
        [DllImport("__Internal")] private static extern void __JoyTrackingLevelUp(int level);
        [DllImport("__Internal")] private static extern void __JoyTrackingVipLevelUp(int level);
        [DllImport("__Internal")] private static extern void __JoyTrackingRetention(int number);
        [DllImport("__Internal")] private static extern void __JoyTrackingJoinGuild();
        [DllImport("__Internal")] private static extern void __JoyTrackingStageComplete();
        [DllImport("__Internal")] private static extern void __JoyTrackingStageCompleteWithNumber(int stageNumber);
        [DllImport("__Internal")] private static extern void __JoyTrackingEvent(string eventName, string jsonContent);

        private void Awake()
        {
            DontDestroyOnLoad(gameObject);
    #if UNITY_IOS && !UNITY_EDITOR
            __JoyBridgeInit(gameObject.name, nameof(OnJoySdkMessage));
    #endif
        }

        public void InitSdk() { Native(() => __JoyInitSdk()); }
        public void ShowSignIn() { Native(() => __JoyShowSignIn()); }
        public void Logout() { Native(() => __JoyLogout()); }
        public void DeleteAccount() { Native(() => __JoyDeleteAccount()); }
        public bool IsSub()
        {
    #if UNITY_IOS && !UNITY_EDITOR
            return __JoyIsSub() != 0;
    #else
            return false;
    #endif
        }

        public void Payment()
        {
            string productId = "1223";
            string orderId = "111";
            string productName = "Name";
            string amount = "25000";
            string serverId = "1";
            string roleId = "role123";
            string extraInfo = "abc|xyz|123|name";
            JoyPayment(productId, orderId, productName, amount, serverId, roleId, extraInfo);
        }

        public void JoyPayment(string productId, string orderId, string productName, string amount,
                        string serverId, string roleId, string extraInfo)
        {
    #if UNITY_IOS && !UNITY_EDITOR
            __JoyPayment(productId ?? "", orderId ?? "", productName ?? "", amount ?? "",
                    serverId ?? "", roleId ?? "", extraInfo ?? "");
    #endif
        }

        public void Maintenance() { Native(() => __JoyMaintenance()); }
        public void FoneVerify() { Native(() => __JoyFoneVerify()); }
        public void ToPage(int pageType) { Native(() => __JoyToPage(pageType)); }

        public void TrackingCreateRole(string roleId) { Native(() => __JoyTrackingCreateRole(roleId ?? "")); }
        public void TrackingTutorialCompleted() { Native(() => __JoyTrackingTutorialCompleted()); }
        public void TrackingPaid(int paidType) { Native(() => __JoyTrackingPaid(paidType)); }
        public void TrackingLevelUp(int level) { Native(() => __JoyTrackingLevelUp(level)); }
        public void TrackingVipLevelUp(int level) { Native(() => __JoyTrackingVipLevelUp(level)); }
        public void TrackingRetention(int number) { Native(() => __JoyTrackingRetention(number)); }
        public void TrackingJoinGuild() { Native(() => __JoyTrackingJoinGuild()); }
        public void TrackingStageComplete() { Native(() => __JoyTrackingStageComplete()); }
        public void TrackingStageComplete(int stageNumber) { Native(() => __JoyTrackingStageCompleteWithNumber(stageNumber)); }
        public void TrackingEvent(string eventName, string jsonContent = "") { Native(() => __JoyTrackingEvent(eventName ?? "", jsonContent ?? "")); }

        public void OnJoySdkMessage(string json)
        {
            Debug.Log("[JoySDKUnity] " + json);
            try
            {
                JoyMessage message = JsonUtility.FromJson<JoyMessage>(json);
                MessageReceived?.Invoke(message);
            }
            catch (Exception ex)
            {
                Debug.LogError("[JoySDKUnity] Invalid callback JSON: " + ex);
            }
        }

        private static void Native(Action action)
        {
    #if UNITY_IOS && !UNITY_EDITOR
            action();
    #endif
        }
    }

    
}