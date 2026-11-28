#if UNITY_IOS
using UnityEditor;
using UnityEditor.Callbacks;
using UnityEditor.iOS.Xcode;
using System.IO;
using UnityEngine;

public static class JoySDKPostProcess
{
    [PostProcessBuild(100)]
    public static void OnPostProcessBuild(
        BuildTarget target,
        string buildPath)
    {
        if (target != BuildTarget.iOS)
            return;

        string pbxPath =
            PBXProject.GetPBXProjectPath(buildPath);

        PBXProject project = new PBXProject();
        project.ReadFromFile(pbxPath);

        string frameworkTarget =
            project.GetUnityFrameworkTargetGuid();

        string mainTarget =
            project.GetUnityMainTargetGuid();

        //
        // Other Linker Flags
        //
        project.AddBuildProperty(
            frameworkTarget,
            "OTHER_LDFLAGS",
            "-ObjC -lc++ -lz"
        );
        project.AddBuildProperty(
            mainTarget,
            "OTHER_LDFLAGS",
            "-ObjC -lc++ -lz"
        );

        string bundlePath = "Frameworks/Plugins/AuthSdk/iOS/jsdk/Assets.bundle";
        
        string fileGuid = project.FindFileGuidByProjectPath(bundlePath);

        if (string.IsNullOrEmpty(fileGuid))
        {
            fileGuid = project.AddFile(
                bundlePath,
                bundlePath,
                PBXSourceTree.Source
            );
        }

        project.AddFileToBuild(mainTarget, fileGuid);

        project.WriteToFile(pbxPath);
    }
}
#endif