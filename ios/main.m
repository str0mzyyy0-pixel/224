#import <UIKit/UIKit.h>
#include <fcntl.h>
#include <unistd.h>
#include <stdio.h>

int teavm_main(int argc, char **argv);

@interface Screen : UIViewController
@property UITextView *text;
@property UIButton *button;
@property NSString *log;
@property NSString *old;
@end

@implementation Screen
- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = UIColor.whiteColor;

    NSString *docs = NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES).firstObject;
    chdir(docs.fileSystemRepresentation);
    self.log = [docs stringByAppendingPathComponent:@"log.txt"];
    self.old = [NSString stringWithContentsOfFile:self.log encoding:NSUTF8StringEncoding error:nil] ?: @"";

    self.button = [UIButton buttonWithType:UIButtonTypeSystem];
    [self.button setTitle:@"Запустить тест" forState:UIControlStateNormal];
    [self.button addTarget:self action:@selector(run) forControlEvents:UIControlEventTouchUpInside];
    self.text = [UITextView new];
    self.text.editable = NO;
    self.text.font = [UIFont fontWithName:@"Menlo" size:16];
    self.text.text = self.old.length ? [@"Прошлый запуск:\n" stringByAppendingString:self.old] : @"";

    CGSize size = self.view.bounds.size;
    self.button.frame = CGRectMake(16, 30, size.width - 32, 50);
    self.button.autoresizingMask = UIViewAutoresizingFlexibleWidth;
    self.text.frame = CGRectMake(16, 90, size.width - 32, size.height - 90);
    self.text.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    [self.view addSubview:self.button];
    [self.view addSubview:self.text];
}

- (void)run {
    self.button.enabled = NO;   // TeaVM's main must run only once per process
    int fd = open(self.log.fileSystemRepresentation, O_WRONLY | O_CREAT | O_TRUNC, 0644);
    dup2(fd, STDOUT_FILENO);
    dup2(fd, STDERR_FILENO);
    close(fd);
    setvbuf(stdout, NULL, _IONBF, 0);

    [NSTimer scheduledTimerWithTimeInterval:0.3 repeats:YES block:^(NSTimer *t) {
        self.text.text = [NSString stringWithContentsOfFile:self.log encoding:NSUTF8StringEncoding error:nil] ?: @"";
    }];

    NSThread *java = [[NSThread alloc] initWithBlock:^{
        static char name[] = "app";
        static char *argv[] = { name, NULL };
        teavm_main(1, argv);
        fflush(stdout);
    }];
    java.stackSize = 8 * 1024 * 1024;
    [java start];
}
@end

@interface AppDelegate : UIResponder <UIApplicationDelegate>
@property UIWindow *window;
@end

@implementation AppDelegate
- (BOOL)application:(UIApplication *)app didFinishLaunchingWithOptions:(NSDictionary *)options {
    self.window = [[UIWindow alloc] initWithFrame:UIScreen.mainScreen.bounds];
    self.window.rootViewController = [Screen new];
    [self.window makeKeyAndVisible];
    return YES;
}
@end

int main(int argc, char *argv[]) {
    @autoreleasepool {
        return UIApplicationMain(argc, argv, nil, @"AppDelegate");
    }
}
