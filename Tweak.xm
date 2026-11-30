#import <Foundation/Foundation.h>
#import <UIKit/UIKit.h>

#define KEYS_URL @"https://msevcov143-cpu.github.io/tskey666777/keys.txt"

@interface UIApplication (AuthHelper)
- (void)checkKey:(NSString *)key app:(UIApplication *)app;
- (UIWindow *)getKeyWindow;
@end

%hook UIApplication

- (UIWindow *)getKeyWindow {
    if (@available(iOS 13.0, *)) {
        for (UIScene *scene in self.connectedScenes) {
            if ([scene isKindOfClass:[UIWindowScene class]]) {
                UIWindowScene *windowScene = (UIWindowScene *)scene;
                for (UIWindow *window in windowScene.windows) {
                    if (window.isKeyWindow) return window;
                }
            }
        }
    }
    return nil;
}

- (void)applicationDidFinishLaunching:(UIApplication *)application {
    NSString *savedKey = [[NSUserDefaults standardUserDefaults] stringForKey:@"ts_key"];
    
    if (savedKey && savedKey.length > 0) {
        [self checkKey:savedKey app:application];
    } else {
        UIAlertController *alert = [UIAlertController alertControllerWithTitle:@"True Skate Auth"
                                                                       message:@"Введите ключ:"
                                                                preferredStyle:UIAlertControllerStyleAlert];
        [alert addTextFieldWithConfigurationHandler:^(UITextField *tf) {
            tf.placeholder = @"Ключ...";
        }];
        [alert addAction:[UIAlertAction actionWithTitle:@"OK" style:UIAlertActionStyleDefault handler:^(UIAlertAction *action) {
            NSString *entered = alert.textFields.firstObject.text;
            [self checkKey:entered app:application];
        }]];
        [alert addAction:[UIAlertAction actionWithTitle:@"Выход" style:UIAlertActionStyleCancel handler:^(UIAlertAction *action) { exit(0); }]];
        
        [[self getKeyWindow].rootViewController presentViewController:alert animated:YES completion:nil];
    }
}

- (void)checkKey:(NSString *)key app:(UIApplication *)app {
    NSURL *url = [NSURL URLWithString:KEYS_URL];
    NSString *list = [NSString stringWithContentsOfURL:url encoding:NSUTF8StringEncoding error:nil];
    
    if ([list containsString:key]) {
        [[NSUserDefaults standardUserDefaults] setObject:key forKey:@"ts_key"];
        [[NSUserDefaults standardUserDefaults] synchronize];
        %orig;
    } else {
        UIAlertController *err = [UIAlertController alertControllerWithTitle:@"Ошибка" message:@"Неверный ключ" preferredStyle:UIAlertControllerStyleAlert];
        [err addAction:[UIAlertAction actionWithTitle:@"Выход" style:UIAlertActionStyleDefault handler:^(UIAlertAction *action) { exit(0); }]];
        [[self getKeyWindow].rootViewController presentViewController:err animated:YES completion:nil];
    }
}

%end
