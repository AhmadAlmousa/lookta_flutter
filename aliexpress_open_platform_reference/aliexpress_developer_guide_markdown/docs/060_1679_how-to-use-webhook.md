# How to use Webhook

- Doc ID: `1679`
- Category path: Open Platform / DropShippers API Developer / Webhook
- Latest update: 2024-10-15 17:02:23
- View count at download: 4316
- Author: WB01227502
- Source: https://openservice.aliexpress.com/doc/doc.htm#/?docId=1679

**STEP1. webhook setting**

Go to the appKey manage page, and switch to the notification tab.

![image](https://ae-open-platform-public.oss-ap-southeast-1.aliyuncs.com/online/oss_截屏2024-08-27 17.32.53_1724751251356__xfR1.png)

In the notification setting page, you should input your callBack url and check the DROPSHIPPER_ORDER_STATUS_UPDATE box to subscribe this topic.

![image](https://ae-open-platform-public.oss-ap-southeast-1.aliyuncs.com/online/oss_截屏2024-09-26 16.33.17_1727339703860__tqxm.png)

**STEP2. testing**

Once above setting steps done, you can test the webhook process by creating an order, pushing the order to go through whole live status, and reviewing if your callback api can receive all the related message.

**Return message body**

PlainBashC++C#CSSDiffHTML/XMLJavaJavascriptMarkdownPHPPythonRubySQL{ "data": { "buyerId": 1861703697, "orderId": 1105933950463697, "orderStatus": "paymentFailedEvent" }, "message_type": 53, "seller_id": "1234", "site": "ae_global", "timestamp": 1719389200}

**"orderStatus" enumerate**

PlainBashC++C#CSSDiffHTML/XMLJavaJavascriptMarkdownPHPPythonRubySQL"paymentFailedEvent""OrderCreated""OrderClosed""PaymentAuthorized""OrderShipped""OrderConfirmed"

**Please note! The above "message_type" is "53". If there are any updates in the future, the return value of "message_type" may be different.**

You can switch to the API Push Log tab, and select the topic you have subscribed, filter by the time range and check if you can receive webhook message as you expect.

![image](https://ae-open-platform-public.oss-ap-southeast-1.aliyuncs.com/online/oss_截屏2024-09-30 17.07.49_1727687405562__7Wqb.png)


## Raw Document Detail JSON

```json
{
  "metadata": {},
  "data": {
    "enContent": "<p><strong style=\"font-size: 24px; color: var(--yq-text-primary);\">STEP1. webhook setting</strong></p><p><span style=\"font-size: 14px; color: var(--yq-text-primary);\">Go to the appKey manage page, and switch to the notification tab.</span></p><p><span style=\"font-size: 14px; color: var(--yq-text-primary);\"><span class=\"ql-cursor\">﻿﻿﻿﻿﻿﻿﻿﻿</span></span><img src=\"https://ae-open-platform-public.oss-ap-southeast-1.aliyuncs.com/online/oss_截屏2024-08-27 17.32.53_1724751251356__xfR1.png\"></p><p><br></p><p><span style=\"font-size: 14px; color: var(--yq-text-primary);\">In the notification setting page, you should input your callBack url and check the DROPSHIPPER_ORDER_STATUS_UPDATE box to subscribe this topic.</span></p><p><span style=\"font-size: 14px; color: var(--yq-text-primary);\"><span class=\"ql-cursor\">﻿﻿﻿</span></span><img src=\"https://ae-open-platform-public.oss-ap-southeast-1.aliyuncs.com/online/oss_截屏2024-09-26 16.33.17_1727339703860__tqxm.png\"></p><p><br></p><p><strong style=\"font-size: 24px; color: var(--yq-text-primary);\">STEP2. testing</strong></p><p><span style=\"font-size: 14px; color: var(--yq-text-primary);\">Once above setting steps done, you can test the webhook process by creating an order, pushing the order to go through whole live status, and reviewing if your callback api can receive all the related message.</span></p><p><br></p><p><strong style=\"font-size: 16px;\">Return message body</strong></p><div class=\"ql-code-block-container\" spellcheck=\"false\"><select class=\"ql-ui\" contenteditable=\"false\"><option value=\"plain\">Plain</option><option value=\"bash\">Bash</option><option value=\"cpp\">C++</option><option value=\"cs\">C#</option><option value=\"css\">CSS</option><option value=\"diff\">Diff</option><option value=\"xml\">HTML/XML</option><option value=\"java\">Java</option><option value=\"javascript\">Javascript</option><option value=\"markdown\">Markdown</option><option value=\"php\">PHP</option><option value=\"python\">Python</option><option value=\"ruby\">Ruby</option><option value=\"sql\">SQL</option></select><div class=\"ql-code-block\" data-language=\"plain\">{</div><div class=\"ql-code-block\" data-language=\"plain\">\t\"data\": {</div><div class=\"ql-code-block\" data-language=\"plain\">\t\t\"buyerId\": 1861703697,</div><div class=\"ql-code-block\" data-language=\"plain\">\t\t\"orderId\": 1105933950463697,</div><div class=\"ql-code-block\" data-language=\"plain\">\t\t\"orderStatus\": \"paymentFailedEvent\"</div><div class=\"ql-code-block\" data-language=\"plain\">\t},</div><div class=\"ql-code-block\" data-language=\"plain\">\t\"message_type\": 53,</div><div class=\"ql-code-block\" data-language=\"plain\">\t\"seller_id\": \"1234\",</div><div class=\"ql-code-block\" data-language=\"plain\">\t\"site\": \"ae_global\",</div><div class=\"ql-code-block\" data-language=\"plain\">\t\"timestamp\": 1719389200</div><div class=\"ql-code-block\" data-language=\"plain\">}</div></div><p><strong style=\"font-size: 16px;\">\"orderStatus\" enumerate</strong></p><div class=\"ql-code-block-container\" spellcheck=\"false\"><select class=\"ql-ui\" contenteditable=\"false\"><option value=\"plain\">Plain</option><option value=\"bash\">Bash</option><option value=\"cpp\">C++</option><option value=\"cs\">C#</option><option value=\"css\">CSS</option><option value=\"diff\">Diff</option><option value=\"xml\">HTML/XML</option><option value=\"java\">Java</option><option value=\"javascript\">Javascript</option><option value=\"markdown\">Markdown</option><option value=\"php\">PHP</option><option value=\"python\">Python</option><option value=\"ruby\">Ruby</option><option value=\"sql\">SQL</option></select><div class=\"ql-code-block\">\"paymentFailedEvent\"</div><div class=\"ql-code-block\">\"OrderCreated\"</div><div class=\"ql-code-block\">\"OrderClosed\"</div><div class=\"ql-code-block\">\"PaymentAuthorized\"</div><div class=\"ql-code-block\">\"OrderShipped\"</div><div class=\"ql-code-block\">\"OrderConfirmed\"</div></div><p><br></p><p><strong>Please note! The above \"message_type\" is \"53\". If there are any updates in the future, the return value of \"message_type\" may be different.</strong></p><p><br></p><p><br></p><p><span style=\"font-size: 14px; color: var(--yq-text-primary);\">You can switch to the API Push Log tab, and select the topic you have subscribed, filter by the time range and check if you can receive webhook message as you expect.&nbsp;</span></p><p><br></p><p><img src=\"https://ae-open-platform-public.oss-ap-southeast-1.aliyuncs.com/online/oss_截屏2024-09-30 17.07.49_1727687405562__7Wqb.png\"></p><p><br></p><p><br></p><p><br></p>",
    "cnTags": [],
    "cnTitle": "",
    "gmtModified": 1728982943000,
    "author": "WB01227502",
    "cnContent": "",
    "gmtCreate": 1723630354000,
    "enTags": [],
    "parentId": 311,
    "enTitle": "How to use Webhook",
    "id": 1679,
    "lastModified": "2024-10-15 17:02:23",
    "views": 4316
  },
  "success": true,
  "httpStatus": "200",
  "errorMessage": "",
  "errorCode": "",
  "errorLevel": ""
}
```
