using Platformer.Core;
using Platformer.Gameplay;
using Platformer.Mechanics;
using UnityEngine;

namespace Platformer.UI
{
    public class StartScreenController : MonoBehaviour
    {
        public GameObject startPanel;
        public Canvas[] gameplayCanvasii;
        public bool freezeGameUntilStart = true;
        public bool isLoggedIn = false;

        public JoySDKUnity joySdk;

        void OnEnable()
        {
            ShowStartScreen();

            if (joySdk != null)
            {
                joySdk.MessageReceived += OnJoySdkMessage;
            }
            else
            {
                Debug.LogError("[StartScreen] JoySDKUnity not found");
            }
        }

        void OnDisable()
        {
            if (joySdk != null)
            {
                joySdk.MessageReceived -= OnJoySdkMessage;
            }
        }

        void ShowStartScreen()
        {
            if (startPanel != null)
                startPanel.SetActive(true);

            foreach (var canvas in gameplayCanvasii)
            {
                if (canvas != null)
                    canvas.gameObject.SetActive(false);
            }

            Time.timeScale = 0;

            if(!isLoggedIn)
            {
 #if UNITY_IOS && !UNITY_EDITOR
            joySdk.ShowSignIn();
#else
            // Test trong Unity Editor
            Debug.Log("[StartScreen] Editor mode -> simulate login success");
#endif
            }
        }

        // Button Enter Game gọi hàm này
        public void EnterGame()
        {
            Debug.Log("[StartScreen] Enter Game -> Maintenance");

            if (joySdk == null)
            {
                Debug.LogError("[StartScreen] JoySDK unavailable");
                return;
            }

#if UNITY_IOS && !UNITY_EDITOR
            joySdk.Maintenance();
#else
            // Test trong Unity Editor
            Debug.Log("[StartScreen] Editor mode -> simulate enter success");
            EnterGameAfterLogin();
#endif
        }

        private void OnJoySdkMessage(JoySDKUnity.JoyMessage message)
        {
            if (message == null)
                return;

            Debug.Log($"[StartScreen] JoySDK callback type={message.type}, code={message.code}"            );

            if (message.type == "login")
            {
                if (message.code == 1)
                {
                    Debug.Log($"[StartScreen] Login success userid={message.data?.userid}");
                    //EnterGameAfterLogin();
                }
                else
                {
                    Debug.LogError(
                        $"[StartScreen] Login failed: {message.data?.message}"
                    );
                }
            } else if (message.type == "maintenance")
            {
                if (message.code == 1)
                {
                    Debug.Log($"[StartScreen] Enter game success");
                    EnterGameAfterLogin();
                }
                else
                {
                    Debug.LogError($"[StartScreen] Enter game failed: {message.data?.message}");
                }
            } else if (message.type == "logout")
            {
                logout();
                Debug.Log($"[StartScreen] Logout success");
                
            }
        }

        private void EnterGameAfterLogin()
        {
            if (startPanel != null)
                startPanel.SetActive(false);

            foreach (var canvas in gameplayCanvasii)
            {
                if (canvas != null)
                    canvas.gameObject.SetActive(true);
            }

            Time.timeScale = 1;

            Simulation.Schedule<EnablePlayerInput>();

            Debug.Log("[StartScreen] Enter game");
        }

        private void logout()
        {
            if (startPanel != null)
                startPanel.SetActive(true);

            Time.timeScale = 0;

            Simulation.Schedule<EnablePlayerInput>();

            Debug.Log("[StartScreen] logout");
        }
    }
}