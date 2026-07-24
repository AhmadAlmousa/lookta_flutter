# Seller authorization introduction

- Doc ID: `1364`
- Category path: Open Platform / Overseas Developers / Developer's Guide / Seller Authorization
- Latest update: 2024-03-29 15:39:35
- View count at download: 19019
- Author: WB01077531
- Source: https://openservice.aliexpress.com/doc/doc.htm#/?docId=1364

If your application needs to access the business data of Aliexpress sellers (like product and order information) through Aliexpress Open Platform, you need to get the authorization from sellers, that is, the “Access Token” required for accessing the sellers’ data. You need to guide the sellers to complete the flow of “using Aliexpress seller account to log in and authorize the application”. This process uses the international OAuth2.0 standard protocol for user authentication and authorization.

Aliexpress Open Platform adopts the “Code for token” mode, described as follows.

## **Service address**

## ![image](https://intranetproxy.alipay.com/skylark/lark/0/2022/png/21756395/1649404241437-f0981897-dc69-464b-8643-11c4381c3eb7.png)**Authorization steps**

The figure below shows the authorization steps:

![image](https://intranetproxy.alipay.com/skylark/lark/0/2022/png/21756395/1643096565942-d2dd4106-af70-4b3f-955c-c9700290bd68.png)

### **1. Concatenate authorization URL**

**Sample link for authorization:**

https://api-sg.aliexpress.com/oauth/authorize?response_type=code&force_auth=true&redirect_uri=${app call back url}&client_id=${appkey}

Note that the “client_id” and “redirect_uri” should be replaced with the ones of your own application.

The following table lists the parameters and their description.

![image](https://intranetproxy.alipay.com/skylark/lark/0/2023/png/21756395/1689824047095-f9b44d58-fecd-41d6-b6b4-e47e2a331067.png)

### **2. Guide sellers to authorize**

Guide a seller to open the above authorization URL through the web browser. The following window with the login panel is displayed. The permissions to be granted to the application after the authorization are listed on the left. The seller selects the country, enters seller account and password, and clicks the “Sign in And Authorize” button to complete the authorization of the application.

**Note**:

Take the following steps to complete the authorization:

1. Authorize using the seller account and password for the MY site.

2. Use the code returned to the callback URL to get the access token.

See the screen capture below.

![image](https://intranetproxy.alipay.com/skylark/lark/0/2022/png/21756395/1643099350441-97a83ffe-cbf1-42d4-89fa-75ebf3f7cd22.png?x-oss-process=image%2Fresize%2Cw_1500)

### **3. Retrieve authorization code**

After the seller completes the authorization, Aliexpress Open Platform will return the authorization code to the callback URL address. Your application can retrieve the code and use it to get the Access Token. The sample authorization code is shown below.

![image](https://intranetproxy.alipay.com/skylark/lark/0/2022/png/21756395/1645612561392-35a4250f-8834-482b-ac5d-db3a5f5c3395.png)

**Note**: This authorization code will expire within 30 minutes. You need to use this code to get the access token before it expires.

### **4. Get the access_token**

#### 4.1 Use the **/auth/token/create** API to get the Access Token (access_token),The request example is the way to access the API through the SDK.

API documentation：

https://openservice.aliexpress.com/doc/api.htm?spm=a2o9m.11193531.0.0.c6053b53IPZLjr#/api?cid=3&path=/auth/token/create&methodType=GET/POST (https://openservice.aliexpress.com/doc/api.htm?spm=a2o9m.11193531.0.0.c6053b53IPZLjr#/api?cid=3&path=/auth/token/create&methodType=GET/POST)

**Sample code: **

PlainBashC++C#CSSDiffHTML/XMLJavaJavascriptMarkdownPHPPythonRubySQLpublic static void main(String[] args) {String url = "https://api-sg.aliexpress.com";String appkey = "your_appkey";String appSecret = "your_appSecret";String action = "/auth/token/create";

IopClient client = new IopClientImpl(url, appkey, appSecret);IopRequest request = new IopRequest();request.setApiName(action);request.addApiParameter("code", "your_code");try {IopResponse response = client.execute(request, Protocol.GOP);System.out.println(JSON.toJSON(response));System.out.println(response.getGopResponseBody());} catch (Exception e) {e.printStackTrace();}}

#### 4.2 use the **HTTP request** to get the Access Token (access_token)

#### HTTP request documentation：

https://openservice.aliexpress.com/doc/doc.htm?spm=a2o9m.11193535.0.0.3d2259b2zcj79W&nodeId=27493&docId=118729#/?docId=1366 (https://openservice.aliexpress.com/doc/doc.htm?spm=a2o9m.11193535.0.0.3d2259b2zcj79W&nodeId=27493&docId=118729#/?docId=1366)

### **5. Save the token**

The access token will expire in a specific period (expires_in). Before it expires, the seller does not need to authorize the application again. You need to save the latest token properly.

### **6. Sample of the token**

**Notes:**

1. The “access_token” and “refresh_token” in this sample are for reference only.

2. For those ISV which migrated from the original open platform,the "user_id" in original open platform corresponds to the "havana_id" here.

PlainBashC++C#CSSDiffHTML/XMLJavaJavascriptMarkdownPHPPythonRubySQL{"refresh_token_valid_time": 4804563378176,"havana_id": "17379911544","expire_time": 4804563378176,"locale": "zh_CN","user_nick": "test1234","access_token": "50000000528VP2cqMgQ9h1pUf85GuepqZzuGae1891407feu3qVtfglCKlIW","refresh_token": "50001001928fJIbsqf6eaUuYiFkuhxlrsHiaCr116e71adsfJuZpon3oieGw","user_id": "200042362","account_platform": "seller_center","refresh_expires_in": 3153599922,"expires_in": 3153599922,"sp": "ae","seller_id": "200042362","account": "test1234@126.com","code": "0","request_id": "212a77bf16509634562801070"}

The following table lists the parameters in the token and their description.

![image](https://intranetproxy.alipay.com/skylark/lark/0/2022/png/21756395/1651028767207-5fc92c7d-318c-46e2-a755-c6bde24ccedc.png)

## **Refresh authorization steps**

### **1. Use “/auth/token/refresh” to refresh the access token**

The returned data structure by “/auth/token/refresh” is the same with that by getting the access token with authorization code. You will get new “access_token” and “refresh_token”. You must save the latest “refresh_token” for getting the new “access_token”. Note that the duration of the access token will be reset, but the duration of the refresh token will not be reset. After the refresh token expires, sellers need to re-authorize your application to generate new access token and refresh token.

## **Usage notes**

1. Sellers do not need to authorize again before the token expires.
2. If “refresh_expires_in” = 0, the access token cannot be refreshed. Only when “refresh_expires_in” > 0, you can call the /auth/token/refresh API to refresh the access token.
3. If token needs to be refreshed, it is recommended to refresh it 30 minutes before the token expires.


## Chinese Content

If your application needs to access the business data of Aliexpress sellers (like product and order information) through Aliexpress Open Platform, you need to get the authorization from sellers, that is, the “Access Token” required for accessing the sellers’ data. You need to guide the sellers to complete the flow of “using Aliexpress seller account to log in and authorize the application”. This process uses the international OAuth2.0 standard protocol for user authentication and authorization.

Aliexpress Open Platform adopts the “Code for token” mode, described as follows.

## **Service address**

## ![image](https://intranetproxy.alipay.com/skylark/lark/0/2022/png/21756395/1649404241437-f0981897-dc69-464b-8643-11c4381c3eb7.png)**Authorization steps**

The figure below shows the authorization steps:

![image](https://intranetproxy.alipay.com/skylark/lark/0/2022/png/21756395/1643096565942-d2dd4106-af70-4b3f-955c-c9700290bd68.png)

### **1. Concatenate authorization URL**

**Sample link for authorization:**

https://api-sg.aliexpress.com/oauth/authorize?response_type=code&force_auth=true&redirect_uri=${app call back url}&client_id=${appkey}

Note that the “client_id” and “redirect_uri” should be replaced with the ones of your own application.

The following table lists the parameters and their description.

![image](https://intranetproxy.alipay.com/skylark/lark/0/2023/png/21756395/1689824047095-f9b44d58-fecd-41d6-b6b4-e47e2a331067.png)

### **2. Guide sellers to authorize**

Guide a seller to open the above authorization URL through the web browser. The following window with the login panel is displayed. The permissions to be granted to the application after the authorization are listed on the left. The seller selects the country, enters seller account and password, and clicks the “Sign in And Authorize” button to complete the authorization of the application.

**Note**:

Take the following steps to complete the authorization:

1. Authorize using the seller account and password for the MY site.

2. Use the code returned to the callback URL to get the access token.

See the screen capture below.

![image](https://intranetproxy.alipay.com/skylark/lark/0/2022/png/21756395/1643099350441-97a83ffe-cbf1-42d4-89fa-75ebf3f7cd22.png?x-oss-process=image%2Fresize%2Cw_1500)

### **3. Retrieve authorization code**

After the seller completes the authorization, Aliexpress Open Platform will return the authorization code to the callback URL address. Your application can retrieve the code and use it to get the Access Token. The sample authorization code is shown below.

![image](https://intranetproxy.alipay.com/skylark/lark/0/2022/png/21756395/1645612561392-35a4250f-8834-482b-ac5d-db3a5f5c3395.png)

**Note**: This authorization code will expire within 30 minutes. You need to use this code to get the access token before it expires.

### **4. Get the access_token**

#### 4.1 Use the **/auth/token/create** API to get the Access Token (access_token),The request example is the way to access the API through the SDK.

API documentation：

https://openservice.aliexpress.com/doc/api.htm?spm=a2o9m.11193531.0.0.c6053b53IPZLjr#/api?cid=3&path=/auth/token/create&methodType=GET/POST (https://openservice.aliexpress.com/doc/api.htm?spm=a2o9m.11193531.0.0.c6053b53IPZLjr#/api?cid=3&path=/auth/token/create&methodType=GET/POST)

**Sample code: **

PlainBashC++C#CSSDiffHTML/XMLJavaJavascriptMarkdownPHPPythonRubySQLpublic static void main(String[] args) {String url = "https://api-sg.aliexpress.com";String appkey = "your_appkey";String appSecret = "your_appSecret";String action = "/auth/token/create";

IopClient client = new IopClientImpl(url, appkey, appSecret);IopRequest request = new IopRequest();request.setApiName(action);request.addApiParameter("code", "your_code");try {IopResponse response = client.execute(request, Protocol.GOP);System.out.println(JSON.toJSON(response));System.out.println(response.getGopResponseBody());} catch (Exception e) {e.printStackTrace();}

#### 4.2 use the **HTTP request** to get the Access Token (access_token)

#### HTTP request documentation：

https://openservice.aliexpress.com/doc/doc.htm?spm=a2o9m.11193535.0.0.3d2259b2zcj79W&nodeId=27493&docId=118729#/?docId=1366 (https://openservice.aliexpress.com/doc/doc.htm?spm=a2o9m.11193535.0.0.3d2259b2zcj79W&nodeId=27493&docId=118729#/?docId=1366)

### **5. Save the token**

The access token will expire in a specific period (expires_in). Before it expires, the seller does not need to authorize the application again. You need to save the latest token properly.

### **6. Sample of the token**

**Notes:**

1. The “access_token” and “refresh_token” in this sample are for reference only.

2. For those ISV which migrated from the original open platform,the "user_id" in original open platform corresponds to the "havana_id" here.

PlainBashC++C#CSSDiffHTML/XMLJavaJavascriptMarkdownPHPPythonRubySQL{"refresh_token_valid_time": 4804563378176,"havana_id": "17379911544","expire_time": 4804563378176,"locale": "zh_CN","user_nick": "test1234","access_token": "50000000528VP2cqMgQ9h1pUf85GuepqZzuGae1891407feu3qVtfglCKlIW","refresh_token": "50001001928fJIbsqf6eaUuYiFkuhxlrsHiaCr116e71adsfJuZpon3oieGw","user_id": "200042362","account_platform": "seller_center","refresh_expires_in": 3153599922,"expires_in": 3153599922,"sp": "ae","seller_id": "200042362","account": "test1234@126.com","code": "0","request_id": "212a77bf16509634562801070"}

The following table lists the parameters in the token and their description.

![image](https://intranetproxy.alipay.com/skylark/lark/0/2022/png/21756395/1651028767207-5fc92c7d-318c-46e2-a755-c6bde24ccedc.png)

## **Refresh authorization steps**

### **1. Use “/auth/token/refresh” to refresh the access token**

The returned data structure by “/auth/token/refresh” is the same with that by getting the access token with authorization code. You will get new “access_token” and “refresh_token”. You must save the latest “refresh_token” for getting the new “access_token”. Note that the duration of the access token will be reset, but the duration of the refresh token will not be reset. After the refresh token expires, sellers need to re-authorize your application to generate new access token and refresh token.

## **Usage notes**

1. Sellers do not need to authorize again before the token expires.
2. If “refresh_expires_in” = 0, the access token cannot be refreshed. Only when “refresh_expires_in” > 0, you can call the /auth/token/refresh API to refresh the access token.
3. If token needs to be refreshed, it is recommended to refresh it 30 minutes before the token expires.


## Raw Document Detail JSON

```json
{
  "metadata": {},
  "data": {
    "enContent": "<p><span style=\"color: rgb(61, 65, 69);\">If your application needs to access the business data of Aliexpress sellers (like product and order information) through Aliexpress Open Platform, you need to get the authorization from sellers, that is, the “Access Token” required for accessing the sellers’ data. You need to guide the sellers to complete the flow of “using Aliexpress seller account to log in and authorize the application”. This process uses the international OAuth2.0 standard protocol for user authentication and authorization.</span></p><p><span style=\"color: rgb(61, 65, 69);\">Aliexpress Open Platform adopts the “Code for token” mode, described as follows.</span></p><h2><strong style=\"color: rgb(31, 38, 51);\">Service address</strong></h2><h2><span style=\"color: rgb(53, 56, 63);\"><img src=\"https://intranetproxy.alipay.com/skylark/lark/0/2022/png/21756395/1649404241437-f0981897-dc69-464b-8643-11c4381c3eb7.png\" width=\"1512\"></span><strong style=\"color: rgb(31, 38, 51);\">Authorization steps</strong></h2><p><span style=\"color: rgb(61, 65, 69);\">The figure below shows the authorization steps:</span></p><p><span style=\"color: rgb(61, 65, 69);\"><img src=\"https://intranetproxy.alipay.com/skylark/lark/0/2022/png/21756395/1643096565942-d2dd4106-af70-4b3f-955c-c9700290bd68.png\" width=\"954\"></span></p><h3><strong style=\"color: rgb(31, 38, 51);\">1. Concatenate authorization URL</strong></h3><p><strong style=\"color: rgb(61, 65, 69);\">Sample link for authorization:</strong></p><p><span style=\"color: rgb(64, 169, 255);\">https://api-sg.aliexpress.com/oauth/authorize?response_type=code&amp;force_auth=true&amp;redirect_uri=${app call back url}&amp;client_id=${appkey}</span></p><p><span style=\"color: rgb(61, 65, 69);\">Note that the “client_id” and “redirect_uri” should be replaced with the ones of your own application.</span></p><p><span style=\"color: rgb(61, 65, 69);\">The following table lists the parameters and their description.</span></p><p><img src=\"https://intranetproxy.alipay.com/skylark/lark/0/2023/png/21756395/1689824047095-f9b44d58-fecd-41d6-b6b4-e47e2a331067.png\" width=\"754\"></p><h3><strong style=\"color: rgb(31, 38, 51);\">2. Guide sellers to authorize</strong></h3><p><span style=\"color: rgb(61, 65, 69);\">Guide a seller to open the above authorization URL through the web browser. The following window with the login panel is displayed. The permissions to be granted to the application after the authorization are listed on the left. The seller selects the country, enters seller account and password, and clicks the “Sign in And Authorize” button to complete the authorization of the application.</span></p><p><strong style=\"color: rgb(61, 65, 69);\">Note</strong><span style=\"color: rgb(61, 65, 69);\">:</span></p><p><span style=\"color: rgb(61, 65, 69);\">Take the following steps to complete the authorization:</span></p><p><span style=\"color: rgb(61, 65, 69);\">1. Authorize using the seller account and password for the MY site.</span></p><p><span style=\"color: rgb(61, 65, 69);\">2. Use the code returned to the callback URL to get the access token.</span></p><p><span style=\"color: rgb(61, 65, 69);\">See the screen capture below.</span></p><p><span style=\"color: rgb(61, 65, 69);\"><img src=\"https://intranetproxy.alipay.com/skylark/lark/0/2022/png/21756395/1643099350441-97a83ffe-cbf1-42d4-89fa-75ebf3f7cd22.png?x-oss-process=image%2Fresize%2Cw_1500\" width=\"1500\"></span></p><h3><strong style=\"color: rgb(31, 38, 51);\">3. Retrieve authorization code</strong></h3><p><span style=\"color: rgb(61, 65, 69);\">After the seller completes the authorization, Aliexpress Open Platform will return the authorization code to the callback URL address. Your application can retrieve the code and use it to get the Access Token. The sample authorization code is shown below.</span></p><p><span style=\"color: rgb(61, 65, 69);\"><img src=\"https://intranetproxy.alipay.com/skylark/lark/0/2022/png/21756395/1645612561392-35a4250f-8834-482b-ac5d-db3a5f5c3395.png\" width=\"1340\"></span></p><p><strong style=\"color: rgb(61, 65, 69);\">Note</strong><span style=\"color: rgb(61, 65, 69);\">: This authorization code will expire within 30 minutes. You need to use this code to get the access token before it expires.</span></p><h3><strong style=\"color: rgb(31, 38, 51);\">4. Get the access_token</strong></h3><h4><span style=\"font-size: 14px;\">4.1 </span>Use the <strong>/auth/token/create</strong> API to get the Access Token (access_token),<span style=\"font-size: 14px;\">The request example is the way to access the API through the SDK.</span></h4><p>API documentation：</p><p><a href=\"https://openservice.aliexpress.com/doc/api.htm?spm=a2o9m.11193531.0.0.c6053b53IPZLjr#/api?cid=3&amp;path=/auth/token/create&amp;methodType=GET/POST\" rel=\"noopener noreferrer\" target=\"_blank\">https://openservice.aliexpress.com/doc/api.htm?spm=a2o9m.11193531.0.0.c6053b53IPZLjr#/api?cid=3&amp;path=/auth/token/create&amp;methodType=GET/POST</a></p><p><strong style=\"color: rgb(61, 65, 69);\">Sample code: </strong></p><div class=\"ql-code-block-container\" spellcheck=\"false\"><select class=\"ql-ui\" contenteditable=\"false\"><option value=\"plain\">Plain</option><option value=\"bash\">Bash</option><option value=\"cpp\">C++</option><option value=\"cs\">C#</option><option value=\"css\">CSS</option><option value=\"diff\">Diff</option><option value=\"xml\">HTML/XML</option><option value=\"java\">Java</option><option value=\"javascript\">Javascript</option><option value=\"markdown\">Markdown</option><option value=\"php\">PHP</option><option value=\"python\">Python</option><option value=\"ruby\">Ruby</option><option value=\"sql\">SQL</option></select><div class=\"ql-code-block\" data-language=\"java\"><span class=\"ql-token hljs-keyword\">public</span> <span class=\"ql-token hljs-keyword\">static</span> <span class=\"ql-token hljs-keyword\">void</span> <span class=\"ql-token hljs-title\">main(String[] args)</span> {</div><div class=\"ql-code-block\" data-language=\"java\"><span class=\"ql-token hljs-type\">String</span> <span class=\"ql-token hljs-variable\">url</span> <span class=\"ql-token hljs-operator\">=</span> <span class=\"ql-token hljs-string\">\"https://api-sg.aliexpress.com\"</span>;</div><div class=\"ql-code-block\" data-language=\"java\"><span class=\"ql-token hljs-type\">String</span> <span class=\"ql-token hljs-variable\">appkey</span> <span class=\"ql-token hljs-operator\">=</span> <span class=\"ql-token hljs-string\">\"your_appkey\"</span>;</div><div class=\"ql-code-block\" data-language=\"java\"><span class=\"ql-token hljs-type\">String</span> <span class=\"ql-token hljs-variable\">appSecret</span> <span class=\"ql-token hljs-operator\">=</span> <span class=\"ql-token hljs-string\">\"your_appSecret\"</span>;</div><div class=\"ql-code-block\" data-language=\"java\"><span class=\"ql-token hljs-type\">String</span> <span class=\"ql-token hljs-variable\">action</span> <span class=\"ql-token hljs-operator\">=</span> <span class=\"ql-token hljs-string\">\"/auth/token/create\"</span>;</div><div class=\"ql-code-block\" data-language=\"java\"><br></div><div class=\"ql-code-block\" data-language=\"java\"><br></div><div class=\"ql-code-block\" data-language=\"java\"><span class=\"ql-token hljs-type\">IopClient</span> <span class=\"ql-token hljs-variable\">client</span> <span class=\"ql-token hljs-operator\">=</span> <span class=\"ql-token hljs-keyword\">new</span> <span class=\"ql-token hljs-title\">IopClientImpl</span>(url, appkey, appSecret);</div><div class=\"ql-code-block\" data-language=\"java\"><span class=\"ql-token hljs-type\">IopRequest</span> <span class=\"ql-token hljs-variable\">request</span> <span class=\"ql-token hljs-operator\">=</span> <span class=\"ql-token hljs-keyword\">new</span> <span class=\"ql-token hljs-title\">IopRequest</span>();</div><div class=\"ql-code-block\" data-language=\"java\">request.setApiName(action);</div><div class=\"ql-code-block\" data-language=\"java\">request.addApiParameter(<span class=\"ql-token hljs-string\">\"code\"</span>, <span class=\"ql-token hljs-string\">\"your_code\"</span>);</div><div class=\"ql-code-block\" data-language=\"java\"><span class=\"ql-token hljs-keyword\">try</span> {</div><div class=\"ql-code-block\" data-language=\"java\"><span class=\"ql-token hljs-type\">IopResponse</span> <span class=\"ql-token hljs-variable\">response</span> <span class=\"ql-token hljs-operator\">=</span> client.execute(request, Protocol.GOP);</div><div class=\"ql-code-block\" data-language=\"java\">System.out.println(JSON.toJSON(response));</div><div class=\"ql-code-block\" data-language=\"java\">System.out.println(response.getGopResponseBody());</div><div class=\"ql-code-block\" data-language=\"java\">} <span class=\"ql-token hljs-keyword\">catch</span> (Exception e) {</div><div class=\"ql-code-block\" data-language=\"java\">e.printStackTrace();</div><div class=\"ql-code-block\" data-language=\"java\">}</div><div class=\"ql-code-block\" data-language=\"java\">}</div></div><h4>4.2 use the <strong>HTTP request</strong> <span style=\"color: rgb(61, 65, 69);\">to get the Access Token (access_token)</span></h4><h4><span style=\"color: rgb(61, 65, 69);\">HTTP request </span><span style=\"font-size: 14px;\">documentation：</span></h4><p><a href=\"https://openservice.aliexpress.com/doc/doc.htm?spm=a2o9m.11193535.0.0.3d2259b2zcj79W&amp;nodeId=27493&amp;docId=118729#/?docId=1366\" rel=\"noopener noreferrer\" target=\"_blank\">https://openservice.aliexpress.com/doc/doc.htm?spm=a2o9m.11193535.0.0.3d2259b2zcj79W&amp;nodeId=27493&amp;docId=118729#/?docId=1366</a></p><h3><strong style=\"color: rgb(31, 38, 51);\">5. Save the token</strong></h3><p><span style=\"color: rgb(61, 65, 69);\">The access token will expire in a specific period (expires_in). Before it expires, the seller does not need to authorize the application again. You need to save the latest token properly.</span></p><h3><strong style=\"color: rgb(31, 38, 51);\">6. Sample of the token</strong></h3><p><strong style=\"color: rgb(61, 65, 69);\">Notes:</strong></p><p><span style=\"color: rgb(61, 65, 69);\">1. The “access_token” and “refresh_token” in this sample are for reference only.</span></p><p><span style=\"color: rgb(61, 65, 69);\">2. </span><span style=\"color: rgb(230, 0, 0);\">For those ISV which migrated from the original open platform,the \"user_id\" in original open platform corresponds to the \"havana_id\" here.</span></p><div class=\"ql-code-block-container\" spellcheck=\"false\"><select class=\"ql-ui\" contenteditable=\"false\"><option value=\"plain\">Plain</option><option value=\"bash\">Bash</option><option value=\"cpp\">C++</option><option value=\"cs\">C#</option><option value=\"css\">CSS</option><option value=\"diff\">Diff</option><option value=\"xml\">HTML/XML</option><option value=\"java\">Java</option><option value=\"javascript\">Javascript</option><option value=\"markdown\">Markdown</option><option value=\"php\">PHP</option><option value=\"python\">Python</option><option value=\"ruby\">Ruby</option><option value=\"sql\">SQL</option></select><div class=\"ql-code-block\" data-language=\"java\">{</div><div class=\"ql-code-block\" data-language=\"java\"><span class=\"ql-token hljs-string\">\"refresh_token_valid_time\"</span>: <span class=\"ql-token hljs-number\">4804563378176</span>,</div><div class=\"ql-code-block\" data-language=\"java\"><span class=\"ql-token hljs-string\">\"havana_id\"</span>: <span class=\"ql-token hljs-string\">\"17379911544\"</span>,</div><div class=\"ql-code-block\" data-language=\"java\"><span class=\"ql-token hljs-string\">\"expire_time\"</span>: <span class=\"ql-token hljs-number\">4804563378176</span>,</div><div class=\"ql-code-block\" data-language=\"java\"><span class=\"ql-token hljs-string\">\"locale\"</span>: <span class=\"ql-token hljs-string\">\"zh_CN\"</span>,</div><div class=\"ql-code-block\" data-language=\"java\"><span class=\"ql-token hljs-string\">\"user_nick\"</span>: <span class=\"ql-token hljs-string\">\"test1234\"</span>,</div><div class=\"ql-code-block\" data-language=\"java\"><span class=\"ql-token hljs-string\">\"access_token\"</span>: <span class=\"ql-token hljs-string\">\"50000000528VP2cqMgQ9h1pUf85GuepqZzuGae1891407feu3qVtfglCKlIW\"</span>,</div><div class=\"ql-code-block\" data-language=\"java\"><span class=\"ql-token hljs-string\">\"refresh_token\"</span>: <span class=\"ql-token hljs-string\">\"50001001928fJIbsqf6eaUuYiFkuhxlrsHiaCr116e71adsfJuZpon3oieGw\"</span>,</div><div class=\"ql-code-block\" data-language=\"java\"><span class=\"ql-token hljs-string\">\"user_id\"</span>: <span class=\"ql-token hljs-string\">\"200042362\"</span>,</div><div class=\"ql-code-block\" data-language=\"java\"><span class=\"ql-token hljs-string\">\"account_platform\"</span>: <span class=\"ql-token hljs-string\">\"seller_center\"</span>,</div><div class=\"ql-code-block\" data-language=\"java\"><span class=\"ql-token hljs-string\">\"refresh_expires_in\"</span>: <span class=\"ql-token hljs-number\">3153599922</span>,</div><div class=\"ql-code-block\" data-language=\"java\"><span class=\"ql-token hljs-string\">\"expires_in\"</span>: <span class=\"ql-token hljs-number\">3153599922</span>,</div><div class=\"ql-code-block\" data-language=\"java\"><span class=\"ql-token hljs-string\">\"sp\"</span>: <span class=\"ql-token hljs-string\">\"ae\"</span>,</div><div class=\"ql-code-block\" data-language=\"java\"><span class=\"ql-token hljs-string\">\"seller_id\"</span>: <span class=\"ql-token hljs-string\">\"200042362\"</span>,</div><div class=\"ql-code-block\" data-language=\"java\"><span class=\"ql-token hljs-string\">\"account\"</span>: <span class=\"ql-token hljs-string\">\"test1234@126.com\"</span>,</div><div class=\"ql-code-block\" data-language=\"java\"><span class=\"ql-token hljs-string\">\"code\"</span>: <span class=\"ql-token hljs-string\">\"0\"</span>,</div><div class=\"ql-code-block\" data-language=\"java\"><span class=\"ql-token hljs-string\">\"request_id\"</span>: <span class=\"ql-token hljs-string\">\"212a77bf16509634562801070\"</span></div><div class=\"ql-code-block\" data-language=\"java\">}</div></div><p><span style=\"color: rgb(61, 65, 69);\">The following table lists the parameters in the token and their description.</span></p><p><span style=\"color: rgb(61, 65, 69);\"><img src=\"https://intranetproxy.alipay.com/skylark/lark/0/2022/png/21756395/1651028767207-5fc92c7d-318c-46e2-a755-c6bde24ccedc.png\" width=\"1510\"></span></p><h2><strong style=\"color: rgb(31, 38, 51);\">Refresh authorization steps</strong></h2><h3><strong style=\"color: rgb(31, 38, 51);\">1. Use “/auth/token/refresh” to refresh the access token</strong></h3><p><span style=\"color: rgb(31, 38, 51);\">The returned data structure by “/auth/token/refresh” is the same with that by getting the access token with authorization code. You will get new “access_token” and “refresh_token”. You must save the latest “refresh_token” for getting the new “access_token”. Note that the duration of the access token will be reset, but the duration of the refresh token will not be reset. After the refresh token expires, sellers need to re-authorize your application to generate new access token and refresh token.</span></p><h2><strong style=\"color: rgb(31, 38, 51);\">Usage notes</strong></h2><ol><li data-list=\"ordered\"><span class=\"ql-ui\" contenteditable=\"false\"></span><span style=\"color: rgb(51, 51, 51); font-size: 14px;\">Sellers do not need to authorize again before the token expires.</span></li><li data-list=\"ordered\"><span class=\"ql-ui\" contenteditable=\"false\"></span><span style=\"color: rgb(61, 65, 69); font-size: 14px;\">If “refresh_expires_in” = 0, the access token cannot be refreshed. Only when “refresh_expires_in” &gt; 0, you can call the /auth/token/refresh API to refresh the access token.</span></li><li data-list=\"ordered\"><span class=\"ql-ui\" contenteditable=\"false\"></span><span style=\"color: rgb(61, 65, 69); font-size: 14px;\">If token needs to be refreshed, it is recommended to refresh it 30 minutes before the token expires.</span></li></ol>",
    "cnTags": [],
    "cnTitle": "Seller authorization introduction",
    "gmtModified": 1711697975000,
    "author": "WB01077531",
    "cnContent": "<p><span style=\"color: rgb(61, 65, 69);\">If your application needs to access the business data of Aliexpress sellers (like product and order information) through Aliexpress Open Platform, you need to get the authorization from sellers, that is, the “Access Token” required for accessing the sellers’ data. You need to guide the sellers to complete the flow of “using Aliexpress seller account to log in and authorize the application”. This process uses the international OAuth2.0 standard protocol for user authentication and authorization.</span></p><p><span style=\"color: rgb(61, 65, 69);\">Aliexpress Open Platform adopts the “Code for token” mode, described as follows.</span></p><h2><strong style=\"color: rgb(31, 38, 51);\">Service address</strong></h2><h2><span style=\"color: rgb(53, 56, 63);\"><img src=\"https://intranetproxy.alipay.com/skylark/lark/0/2022/png/21756395/1649404241437-f0981897-dc69-464b-8643-11c4381c3eb7.png\" width=\"1512\"></span><strong style=\"color: rgb(31, 38, 51);\">Authorization steps</strong></h2><p><span style=\"color: rgb(61, 65, 69);\">The figure below shows the authorization steps:</span></p><p><span style=\"color: rgb(61, 65, 69);\"><img src=\"https://intranetproxy.alipay.com/skylark/lark/0/2022/png/21756395/1643096565942-d2dd4106-af70-4b3f-955c-c9700290bd68.png\" width=\"954\"></span></p><h3><strong style=\"color: rgb(31, 38, 51);\">1. Concatenate authorization URL</strong></h3><p><strong style=\"color: rgb(61, 65, 69);\">Sample link for authorization:</strong></p><p><span style=\"color: rgb(64, 169, 255);\">https://api-sg.aliexpress.com/oauth/authorize?response_type=code&amp;force_auth=true&amp;redirect_uri=${app call back url}&amp;client_id=${appkey}</span></p><p><span style=\"color: rgb(61, 65, 69);\">Note that the “client_id” and “redirect_uri” should be replaced with the ones of your own application.</span></p><p><span style=\"color: rgb(61, 65, 69);\">The following table lists the parameters and their description.</span></p><p><span style=\"color: rgb(61, 65, 69);\"><img src=\"https://intranetproxy.alipay.com/skylark/lark/0/2023/png/21756395/1689824047095-f9b44d58-fecd-41d6-b6b4-e47e2a331067.png\" width=\"754\"></span></p><h3><strong style=\"color: rgb(31, 38, 51);\">2. Guide sellers to authorize</strong></h3><p><span style=\"color: rgb(61, 65, 69);\">Guide a seller to open the above authorization URL through the web browser. The following window with the login panel is displayed. The permissions to be granted to the application after the authorization are listed on the left. The seller selects the country, enters seller account and password, and clicks the “Sign in And Authorize” button to complete the authorization of the application.</span></p><p><strong style=\"color: rgb(61, 65, 69);\">Note</strong><span style=\"color: rgb(61, 65, 69);\">:</span></p><p><span style=\"color: rgb(61, 65, 69);\">Take the following steps to complete the authorization:</span></p><p><span style=\"color: rgb(61, 65, 69);\">1. Authorize using the seller account and password for the MY site.</span></p><p><span style=\"color: rgb(61, 65, 69);\">2. Use the code returned to the callback URL to get the access token.</span></p><p><span style=\"color: rgb(61, 65, 69);\">See the screen capture below.</span></p><p><span style=\"color: rgb(61, 65, 69);\"><img src=\"https://intranetproxy.alipay.com/skylark/lark/0/2022/png/21756395/1643099350441-97a83ffe-cbf1-42d4-89fa-75ebf3f7cd22.png?x-oss-process=image%2Fresize%2Cw_1500\" width=\"1500\"></span></p><h3><strong style=\"color: rgb(31, 38, 51);\">3. Retrieve authorization code</strong></h3><p><span style=\"color: rgb(61, 65, 69);\">After the seller completes the authorization, Aliexpress Open Platform will return the authorization code to the callback URL address. Your application can retrieve the code and use it to get the Access Token. The sample authorization code is shown below.</span></p><p><span style=\"color: rgb(61, 65, 69);\"><img src=\"https://intranetproxy.alipay.com/skylark/lark/0/2022/png/21756395/1645612561392-35a4250f-8834-482b-ac5d-db3a5f5c3395.png\" width=\"1340\"></span></p><p><strong style=\"color: rgb(61, 65, 69);\">Note</strong><span style=\"color: rgb(61, 65, 69);\">: This authorization code will expire within 30 minutes. You need to use this code to get the access token before it expires.</span></p><h3><strong style=\"color: rgb(31, 38, 51);\">4. Get the access_token</strong></h3><h4><span style=\"font-size: 14px;\">4.1 </span>Use the <strong>/auth/token/create</strong> API to get the Access Token (access_token),<span style=\"font-size: 14px;\">The request example is the way to access the API through the SDK.</span></h4><p>API documentation：</p><p><a href=\"https://openservice.aliexpress.com/doc/api.htm?spm=a2o9m.11193531.0.0.c6053b53IPZLjr#/api?cid=3&amp;path=/auth/token/create&amp;methodType=GET/POST\" rel=\"noopener noreferrer\" target=\"_blank\">https://openservice.aliexpress.com/doc/api.htm?spm=a2o9m.11193531.0.0.c6053b53IPZLjr#/api?cid=3&amp;path=/auth/token/create&amp;methodType=GET/POST</a></p><p><strong style=\"color: rgb(61, 65, 69);\">Sample code: </strong></p><div class=\"ql-code-block-container\" spellcheck=\"false\"><select class=\"ql-ui\" contenteditable=\"false\"><option value=\"plain\">Plain</option><option value=\"bash\">Bash</option><option value=\"cpp\">C++</option><option value=\"cs\">C#</option><option value=\"css\">CSS</option><option value=\"diff\">Diff</option><option value=\"xml\">HTML/XML</option><option value=\"java\">Java</option><option value=\"javascript\">Javascript</option><option value=\"markdown\">Markdown</option><option value=\"php\">PHP</option><option value=\"python\">Python</option><option value=\"ruby\">Ruby</option><option value=\"sql\">SQL</option></select><div class=\"ql-code-block\" data-language=\"plain\">public static void main(String[] args) {</div><div class=\"ql-code-block\" data-language=\"plain\">String url = \"https://api-sg.aliexpress.com\";</div><div class=\"ql-code-block\" data-language=\"plain\">String appkey = \"your_appkey\";</div><div class=\"ql-code-block\" data-language=\"plain\">String appSecret = \"your_appSecret\";</div><div class=\"ql-code-block\" data-language=\"plain\">String action = \"/auth/token/create\";</div><div class=\"ql-code-block\" data-language=\"plain\"><br></div><div class=\"ql-code-block\" data-language=\"plain\"><br></div><div class=\"ql-code-block\" data-language=\"plain\"><br></div><div class=\"ql-code-block\" data-language=\"plain\"><br></div><div class=\"ql-code-block\" data-language=\"plain\">IopClient client = new IopClientImpl(url, appkey, appSecret);</div><div class=\"ql-code-block\" data-language=\"plain\">IopRequest request = new IopRequest();</div><div class=\"ql-code-block\" data-language=\"plain\">request.setApiName(action);</div><div class=\"ql-code-block\" data-language=\"plain\">request.addApiParameter(\"code\", \"your_code\");</div><div class=\"ql-code-block\" data-language=\"plain\">try {</div><div class=\"ql-code-block\" data-language=\"plain\">IopResponse response = client.execute(request, Protocol.GOP);</div><div class=\"ql-code-block\" data-language=\"plain\">System.out.println(JSON.toJSON(response));</div><div class=\"ql-code-block\" data-language=\"plain\">System.out.println(response.getGopResponseBody());</div><div class=\"ql-code-block\" data-language=\"plain\">} catch (Exception e) {</div><div class=\"ql-code-block\" data-language=\"plain\">e.printStackTrace();</div><div class=\"ql-code-block\" data-language=\"plain\">}</div></div><h4>4.2 use the <strong>HTTP request</strong> <span style=\"color: rgb(61, 65, 69);\">to get the Access Token (access_token)</span></h4><h4><span style=\"color: rgb(61, 65, 69);\">HTTP request </span><span style=\"font-size: 14px;\">documentation：</span></h4><p><a href=\"https://openservice.aliexpress.com/doc/doc.htm?spm=a2o9m.11193535.0.0.3d2259b2zcj79W&amp;nodeId=27493&amp;docId=118729#/?docId=1366\" rel=\"noopener noreferrer\" target=\"_blank\">https://openservice.aliexpress.com/doc/doc.htm?spm=a2o9m.11193535.0.0.3d2259b2zcj79W&amp;nodeId=27493&amp;docId=118729#/?docId=1366</a></p><h3><strong style=\"color: rgb(31, 38, 51);\">5. Save the token</strong></h3><p><span style=\"color: rgb(61, 65, 69);\">The access token will expire in a specific period (expires_in). Before it expires, the seller does not need to authorize the application again. You need to save the latest token properly.</span></p><h3><strong style=\"color: rgb(31, 38, 51);\">6. Sample of the token</strong></h3><p><strong style=\"color: rgb(61, 65, 69);\">Notes:</strong></p><p><span style=\"color: rgb(61, 65, 69);\">1. The “access_token” and “refresh_token” in this sample are for reference only.</span></p><p><span style=\"color: rgb(61, 65, 69);\">2. </span><span style=\"color: rgb(230, 0, 0);\">For those ISV which migrated from the original open platform,the \"user_id\" in original open platform corresponds to the \"havana_id\" here.</span></p><div class=\"ql-code-block-container\" spellcheck=\"false\"><select class=\"ql-ui\" contenteditable=\"false\"><option value=\"plain\">Plain</option><option value=\"bash\">Bash</option><option value=\"cpp\">C++</option><option value=\"cs\">C#</option><option value=\"css\">CSS</option><option value=\"diff\">Diff</option><option value=\"xml\">HTML/XML</option><option value=\"java\">Java</option><option value=\"javascript\">Javascript</option><option value=\"markdown\">Markdown</option><option value=\"php\">PHP</option><option value=\"python\">Python</option><option value=\"ruby\">Ruby</option><option value=\"sql\">SQL</option></select><div class=\"ql-code-block\" data-language=\"plain\">{</div><div class=\"ql-code-block\" data-language=\"plain\">\"refresh_token_valid_time\": 4804563378176,</div><div class=\"ql-code-block\" data-language=\"plain\">\"havana_id\": \"17379911544\",</div><div class=\"ql-code-block\" data-language=\"plain\">\"expire_time\": 4804563378176,</div><div class=\"ql-code-block\" data-language=\"plain\">\"locale\": \"zh_CN\",</div><div class=\"ql-code-block\" data-language=\"plain\">\"user_nick\": \"test1234\",</div><div class=\"ql-code-block\" data-language=\"plain\">\"access_token\": \"50000000528VP2cqMgQ9h1pUf85GuepqZzuGae1891407feu3qVtfglCKlIW\",</div><div class=\"ql-code-block\" data-language=\"plain\">\"refresh_token\": \"50001001928fJIbsqf6eaUuYiFkuhxlrsHiaCr116e71adsfJuZpon3oieGw\",</div><div class=\"ql-code-block\" data-language=\"plain\">\"user_id\": \"200042362\",</div><div class=\"ql-code-block\" data-language=\"plain\">\"account_platform\": \"seller_center\",</div><div class=\"ql-code-block\" data-language=\"plain\">\"refresh_expires_in\": 3153599922,</div><div class=\"ql-code-block\" data-language=\"plain\">\"expires_in\": 3153599922,</div><div class=\"ql-code-block\" data-language=\"plain\">\"sp\": \"ae\",</div><div class=\"ql-code-block\" data-language=\"plain\">\"seller_id\": \"200042362\",</div><div class=\"ql-code-block\" data-language=\"plain\">\"account\": \"test1234@126.com\",</div><div class=\"ql-code-block\" data-language=\"plain\">\"code\": \"0\",</div><div class=\"ql-code-block\" data-language=\"plain\">\"request_id\": \"212a77bf16509634562801070\"</div><div class=\"ql-code-block\" data-language=\"plain\">}</div></div><p><span style=\"color: rgb(61, 65, 69);\">The following table lists the parameters in the token and their description.</span></p><p><span style=\"color: rgb(61, 65, 69);\"><img src=\"https://intranetproxy.alipay.com/skylark/lark/0/2022/png/21756395/1651028767207-5fc92c7d-318c-46e2-a755-c6bde24ccedc.png\" width=\"1510\"></span></p><h2><strong style=\"color: rgb(31, 38, 51);\">Refresh authorization steps</strong></h2><h3><strong style=\"color: rgb(31, 38, 51);\">1. Use “/auth/token/refresh” to refresh the access token</strong></h3><p><span style=\"color: rgb(31, 38, 51);\">The returned data structure by “/auth/token/refresh” is the same with that by getting the access token with authorization code. You will get new “access_token” and “refresh_token”. You must save the latest “refresh_token” for getting the new “access_token”. Note that the duration of the access token will be reset, but the duration of the refresh token will not be reset. After the refresh token expires, sellers need to re-authorize your application to generate new access token and refresh token.</span></p><h2><strong style=\"color: rgb(31, 38, 51);\">Usage notes</strong></h2><ol><li data-list=\"ordered\"><span class=\"ql-ui\" contenteditable=\"false\"></span><span style=\"color: rgb(51, 51, 51); font-size: 14px;\">Sellers do not need to authorize again before the token expires.</span></li><li data-list=\"ordered\"><span class=\"ql-ui\" contenteditable=\"false\"></span><span style=\"color: rgb(61, 65, 69); font-size: 14px;\">If “refresh_expires_in” = 0, the access token cannot be refreshed. Only when “refresh_expires_in” &gt; 0, you can call the /auth/token/refresh API to refresh the access token.</span></li><li data-list=\"ordered\"><span class=\"ql-ui\" contenteditable=\"false\"></span><span style=\"color: rgb(61, 65, 69); font-size: 14px;\">If token needs to be refreshed, it is recommended to refresh it 30 minutes before the token expires.</span></li></ol>",
    "gmtCreate": 1692085433000,
    "enTags": [],
    "parentId": 283,
    "enTitle": "Seller authorization introduction",
    "id": 1364,
    "lastModified": "2024-03-29 15:39:35",
    "views": 19019
  },
  "success": true,
  "httpStatus": "200",
  "errorMessage": "",
  "errorCode": "",
  "errorLevel": ""
}
```
