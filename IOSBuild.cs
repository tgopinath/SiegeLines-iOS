// iPhone build for Siege Lines. build-ios.sh copies this file into the game's Assets/Editor before building;
// it is not part of the game's own repo.
//   Unity -batchmode -nographics -projectPath game -buildTarget iOS -executeMethod IOSBuild.BuildXcodeProject
using System;
using System.IO;
using System.Linq;
using UnityEditor;
using UnityEditor.Build.Reporting;
using UnityEngine;

public static class IOSBuild
{
    public static void BuildXcodeProject()
    {
        bool ok = false;
        try
        {
            // The game's own setup (the same step its Android build runs first).
            SiegeLines.EditorTools.ProjectSetup.Apply(); SiegeLines.EditorTools.LevelBaker.Bake();
            PlayerSettings.SetApplicationIdentifier(UnityEditor.Build.NamedBuildTarget.iOS, "com.gopinath.siegelines");
            PlayerSettings.iOS.appleDeveloperTeamID = "22CAB8R3V5";
            PlayerSettings.iOS.appleEnableAutomaticSigning = true;
            PlayerSettings.iOS.targetDevice = iOSTargetDevice.iPhoneOnly;
            PlayerSettings.iOS.targetOSVersionString = "15.0";
            PlayerSettings.iOS.sdkVersion = iOSSdkVersion.DeviceSDK;

            string output = Path.GetFullPath(Path.Combine(Application.dataPath, "..", "..", "xcode"));
            var scenes = EditorBuildSettings.scenes.Where(s => s.enabled).Select(s => s.path).ToArray();
            if (scenes.Length == 0) throw new InvalidOperationException("No scenes to build.");
            BuildReport report = BuildPipeline.BuildPlayer(new BuildPlayerOptions
            {
                scenes = scenes,
                locationPathName = output,
                target = BuildTarget.iOS,
                targetGroup = BuildTargetGroup.iOS,
                options = BuildOptions.None,
            });
            Debug.Log($"[IOSBuild] {report.summary.result}: {output} ({report.summary.totalErrors} errors)");
            ok = report.summary.result == BuildResult.Succeeded;
        }
        catch (Exception e) { Debug.LogException(e); }
        EditorApplication.Exit(ok ? 0 : 1);
    }
}
