/**
 * Copyright (C) 2003-2020, Foxit Software Inc..
 * All Rights Reserved.
 *
 * http://www.foxitsoftware.com
 *
 * The following code is copyrighted and is the proprietary of Foxit Software Inc.. It is not allowed to
 * distribute any parts of Foxit PDF SDK for iOS to third party or public without permission unless an agreement
 * is signed between Foxit Software Inc. and customers to explicitly grant customers permissions.
 * Review legal.txt for additional license and legal information.
 */

using Foundation;
using UIKit;

namespace CompletePdfViewer
{
    // Apps built with the 27.0 SDK or later must use the UIKit scene lifecycle,
    // otherwise the app crashes at launch. The window and root view controller
    // are created here instead of in AppDelegate.FinishedLaunching.
    [Register("SceneDelegate")]
    public class SceneDelegate : UIWindowSceneDelegate
    {
        public override UIWindow Window { get; set; }

        [Export("scene:willConnectToSession:options:")]
        public void WillConnect(UIScene scene, UISceneSession session, UISceneConnectionOptions options)
        {
            if (scene is UIWindowScene windowScene)
            {
                Window = new UIWindow(windowScene);
                Window.RootViewController = AppDelegate.CreateRootViewController();
                Window.MakeKeyAndVisible();
            }
        }
    }
}
