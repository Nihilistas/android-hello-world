#include "android_native_app_glue.h"
#include "android_native_app_glue.c"
#include "android/log.h"

void android_main(struct android_app* androidApp)
{
	// NOTE: here you can init non-rendering stuff
	
    while(androidApp->window == 0)
    {
        int events;
        struct android_poll_source* source;
        int ident;
        if ((ident = ALooper_pollOnce(-1, NULL, &events, (void**)&source)) >= 0)
        {
            if (source != NULL)
            {
                source->process(androidApp, source);
            }
        }
    }

    // NOTE: from here on rendering window is available
            
    // NOTE: Update loop starts here
    while(true)
    {
        int events;
        struct android_poll_source* source;
        int ident;
        while ((ident = ALooper_pollOnce(0, NULL, &events, (void**)&source)) >= 0)
        {
            if (source != NULL)
            {
                source->process(androidApp, source);
            }
        }

        __android_log_print(ANDROID_LOG_INFO, "TESTING", "Hello world!");
    }
}
