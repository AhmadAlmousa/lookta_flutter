# [Important] Aliexpress Open Platform Developers Notice

- Doc ID: `1392`
- Category path: Open Platform / Affiliate Developers / Notice
- Latest update: 2025-05-06 11:47:05
- View count at download: 9954
- Author: 牧友
- Source: https://openservice.aliexpress.com/doc/doc.htm#/?docId=1392

# 1. Background

In order to provide AliExpress developers with more stable service, AliExpress has launched a new open platform: openservice.aliexpress.com. The previous AliExpress open platform (https://developers.aliexpress.com/en), also known as Taobao Open Platform(TOP) already offline, while the data(appkey,appsecret, etc.) of developers has been migrated to new platform.

According to this, some operations/adjustments needs to be done by developers, which will be described in the following sections. Please follow the documentation carefully, otherwise your business will be impacted.

# 2. Influenced Developers

1. Commercial Developer
2. Self Developer
3. Affiliates API
4. Drop Shipping

# 3. Actions to be Taken by Developers

**Note****:**

The following steps mainly apply to the developers who have already integrated with Aliexpress in the previous open platform. For new developers, please refer to the documentation: https://openservice.aliexpress.com/doc/doc.htm?spm=a2o9m.11193487.0.0.372eee0ce8HtPC&nodeId=27493&docId=118729#/?docId=1391 (https://openservice.aliexpress.com/doc/doc.htm?spm=a2o9m.11193487.0.0.372eee0ce8HtPC&nodeId=27493&docId=118729#/?docId=1391)

## Step 1

Login into: https://openservice.aliexpress.com/ (https://openservice.aliexpress.com/)，using account and password in previous open platform

## Step2 Fill in Profile

1. Please choose the correct developer type，e.g. if you were registered as Commercial Developer in previous open platform, please also select Commercial developer in new open platform. Incorrect slection might influence the subsequent app creation in new open platform.
2. After logged in, please click the "Profile" button in the top-right zone, as the following picture shows.

![image](https://ae-open-platform-public.oss-ap-southeast-1.aliyuncs.com/online/oss_48075166-7BE8-464F-B79E-F17555AD8A2F_1715066678536__vxdA.png)

The following information needs to be filled in after choose the country/region and developer type:

### For Affliate developer

Corporation：the partner type should be Affiliate (corporation）or Affiliate (individual）：refer to below

![image](https://intranetproxy.alipay.com/skylark/lark/0/2023/png/21756395/1678171739091-781e6a71-4f42-422e-a9a5-ca3c63066a6d.png)

![image](https://intranetproxy.alipay.com/skylark/lark/0/2023/png/21756395/1678171858154-10d51967-c12b-4734-a063-ea10513b3e1e.png)

![image](https://intranetproxy.alipay.com/skylark/lark/0/2023/png/21756395/1678171972124-106c85ca-8a72-4510-bbef-fe1a4d045786.png)

## Step 3

Enter into APP console (https://openservice.aliexpress.com/app/index.htm?app/list?_k=6otm31 (https://openservice.aliexpress.com/app/index.htm?app/list?_k=6otm31)), and check whether the appkey and appsecret have been migrated successfully.

Notice: Please do not make any further modification before finishing step 4 and step 5.

## Step 4 Authorization Process Upgrade(Obtain token)

The way to obtain the token has changed a bit, compared with Taobao Open Platform.

Please refer to the documentation: https://openservice.aliexpress.com/doc/doc.htm#/?docId=1364 (https://openservice.aliexpress.com/doc/doc.htm#/?docId=1364)

## Step 5 API Invocation Process Upgrade

### 5.1 Using pure http to invoke API (after Mar.1st)

Change the endpoint to https://openservice.aliexpress.com/doc/api.htm?api?cid=3&path=/auth/token/security/create&methodType=GET/POST (https://openservice.aliexpress.com/doc/api.htm?api?cid=3&path=/auth/token/security/create&methodType=GET/POST)

Make sure the replacement is made in correct way.

**Example:**

Before replacement:

http://gw.api.taobao.com/router/rest?app_key=24734337&method=aliexpress.offer.product.query&v=2.0&sign=7E63D24D8B28800B94FC151436DFEE7A&timestamp=2022-06-15+11%3A54%3A52&partner_id=top-apitools&session=50000400e43kCExnqC93GWjMwiywHecjTel0ucGlNIzfxxBDwKMhUI411f20e1acnhs&format=json&sign_method=md5&product_id=1307422965 (http://gw.api.taobao.com/router/rest?app_key=24734337&method=aliexpress.offer.product.query&v=2.0&sign=7E63D24D8B28800B94FC151436DFEE7A&timestamp=2022-06-15+11%3A54%3A52&partner_id=top-apitools&session=50000400e43kCExnqC93GWjMwiywHecjTel0ucGlNIzfxxBDwKMhUI411f20e1acnhs&format=json&sign_method=md5&product_id=1307422965)

After replacement:

https://api-sg.aliexpress.com/sync?app_key=24734337&method=aliexpress.offer.product.query&v=2.0&sign=A7D42DA3D532D5070CD260CA9D707F16&timestamp=2022-06-15+11%3A51%3A06&partner_id=top-apitools&session=50000400e43kCExnqC93GWjMwiywHecjTel0ucGlNIzfxxBDwKMhUI411f20e1acnhs&format=json&sign_method=md5&product_id=1307422965 (https://api-sg.aliexpress.com/sync?app_key=24734337&method=aliexpress.offer.product.query&v=2.0&sign=A7D42DA3D532D5070CD260CA9D707F16&timestamp=2022-06-15+11%3A51%3A06&partner_id=top-apitools&session=50000400e43kCExnqC93GWjMwiywHecjTel0ucGlNIzfxxBDwKMhUI411f20e1acnhs&format=json&sign_method=md5&product_id=1307422965)

Although the the migration made the API invoking compatiable between Taobao Open Platform and New Open platform, we suggest that reading the API invoking documentation: https://openservice.aliexpress.com/doc/doc.htm?nodeId=27493&docId=118729#/?docId=1389 (https://openservice.aliexpress.com/doc/doc.htm?nodeId=27493&docId=118729#/?docId=1389)

**5.2 Using SDK to invoke API**

⚠️ Please notice: the future changes in APIs(whether the upgrade of existed APIs or totally new APIs) will not be reflected in the old SDK, but only in new SDK. Therefore, 2 options could be derived for developers:

1. If the developer has no willingness to integrate with the potential new features, just change the endpoint in the previous SDK to: https://openservice.aliexpress.com/doc/api.htm?api?cid=3&path=/auth/token/security/create&methodType=GET/POST (https://openservice.aliexpress.com/doc/api.htm?api?cid=3&path=/auth/token/security/create&methodType=GET/POST)

Otherwise, please upgrade to the new SDK, referred to the documentation: https://openservice.aliexpress.com/doc/doc.htm?nodeId=27493&docId=118729#/?docId=1390 (https://openservice.aliexpress.com/doc/doc.htm?nodeId=27493&docId=118729#/?docId=1390)

After finishing step 4 and step 5, going alive to the production environment.

# contact us

You can submit a ticket to the AEOP open platform, or contact us by email

ticket url：https://openservice.aliexpress.com/support/index.htm?myTicket?_k=qwzbnv (https://openservice.aliexpress.com/support/index.htm?myTicket?_k=qwzbnv)

affiliates Email：affiliates@service.alibaba.com

# FAQ

1.Do I need to register a new account on the new open platform？

You don’t need to register a new account during the migration. After we complete the data migration, you can use your existing developer account to log in to the new platform.


## Chinese Content

# 1. Background

In order to provide AliExpress developers with more stable service, AliExpress has launched a new open platform: openservice.aliexpress.com. The previous AliExpress open platform (https://developers.aliexpress.com/en) (https://developers.aliexpress.com/en),), also known as Taobao Open Platform(TOP) will be gradually offline within one month, while the data(appkey,appsecret, etc.) of developers will be migrated to the new platform.

According to this, some operations/adjustments needs to be done by developers, which will be described in the following sections. Please follow the documentation carefully, otherwise your business will be impacted.

# 2. Influenced Developers

1. Commercial Developer
2. Self Developer
3. Affiliates API
4. Drop Shipping

# 3. Actions to be Taken by Developers

**Note****:**

The following steps mainly apply to the developers who have already integrated with Aliexpress in the previous open platform. For new developers, please refer to the documentation: https://open.aliexpress.com/doc/doc.htm?nodeId=27493&docId=118729#/?docId=727 (https://open.aliexpress.com/doc/doc.htm?nodeId=27493&docId=118729#/?docId=727)

## Step 1

Login into: https://open.aliexpress.com/ (https://api-sg.aliexpress.com/oauth/authorize?response_type=code&client_id=500054&redirect_uri=https%3A%2F%2Fmember.aliexpress.com%2Fuser%2Fae-login%3Ftraffic%3Disv%26redirect%3Dhttps%253A%252F%252Fopen.aliexpress.com%252F&locale=en_US)，using account and password in previous open platform

## Step2 Fill in Profile

1. Please choose the correct developer type，e.g. if you were registered as Commercial Developer in previous open platform, please also select Commercial developer in new open platform. Incorrect slection might influence the subsequent app creation in new open platform.
2. After logged in, please click the "Profile" button in the top-right zone, as the following picture shows.

![image](https://intranetproxy.alipay.com/skylark/lark/0/2023/png/21756395/1678260820889-a7e1a80c-855e-4f0f-9f41-308ed09d0ff1.png)

The folowing information needs to be filled in after choose the country/region and developer type:

### （1）For Commercial Developer && Self Developer

![image](https://intranetproxy.alipay.com/skylark/lark/0/2023/png/21756395/1678171451177-cad325d7-65cb-47ee-b9f0-89f55eb43135.png)

![image](https://intranetproxy.alipay.com/skylark/lark/0/2023/png/21756395/1678171615432-a26a9d4f-2f2b-43d1-a62f-1e9bcc42c0a1.png)

![image](https://intranetproxy.alipay.com/skylark/lark/0/2023/png/21756395/1678171682295-25ee37e9-4d78-4729-906a-5d96bde80f01.png)

### （2）For Affliate or Dropshipping developer

Corporation：content of form is same with (1)，the partner type should be Affiliate (corporation）or Dropshipping (corporation）

Affiliate (individual）or Dropshipping (individual）：refer to below

![image](https://intranetproxy.alipay.com/skylark/lark/0/2023/png/21756395/1678171739091-781e6a71-4f42-422e-a9a5-ca3c63066a6d.png)

![image](https://intranetproxy.alipay.com/skylark/lark/0/2023/png/21756395/1678171858154-10d51967-c12b-4734-a063-ea10513b3e1e.png)

![image](https://intranetproxy.alipay.com/skylark/lark/0/2023/png/21756395/1678171972124-106c85ca-8a72-4510-bbef-fe1a4d045786.png)

## Step 3

Enter into APP console (https://open.aliexpress.com/app/index.htm#/app/list?_k=3pqlnn (https://open.aliexpress.com/app/index.htm#/app/list?_k=3pqlnn)), and check whether the appkey and appsecret have been migrated successfully.

Notice: Please do not make any further modification before finishing step 4 and step 5.

## Step 4 Authorization Process Upgrade(Obtain token)

The way to obtain the token has changed a bit, compared with Taobao Open Platform.

Please refer to the documentation: https://open.aliexpress.com/doc/doc.htm?nodeId=27493&docId=118729#/?docId=730 (https://open.aliexpress.com/doc/doc.htm?nodeId=27493&docId=118729#/?docId=730)

## Step 5 API Invocation Process Upgrade

### 5.1 Using pure http to invoke API (after Mar.1st)

Change the endpoint to https://api-sg.aliexpress.com/sync (https://api-sg.aliexpress.com/sync)

Make sure the replacement is made in correct way.

**Example:**

Before replacement:

http://gw.api.taobao.com/router/rest?app_key=24734337&method=aliexpress.offer.product.query&v=2.0&sign=7E63D24D8B28800B94FC151436DFEE7A&timestamp=2022-06-15+11%3A54%3A52&partner_id=top-apitools&session=50000400e43kCExnqC93GWjMwiywHecjTel0ucGlNIzfxxBDwKMhUI411f20e1acnhs&format=json&sign_method=md5&product_id=1307422965 (http://gw.api.taobao.com/router/rest?app_key=24734337&method=aliexpress.offer.product.query&v=2.0&sign=7E63D24D8B28800B94FC151436DFEE7A&timestamp=2022-06-15+11%3A54%3A52&partner_id=top-apitools&session=50000400e43kCExnqC93GWjMwiywHecjTel0ucGlNIzfxxBDwKMhUI411f20e1acnhs&format=json&sign_method=md5&product_id=1307422965)

After replacement:

https://api-sg.aliexpress.com/sync?app_key=24734337&method=aliexpress.offer.product.query&v=2.0&sign=A7D42DA3D532D5070CD260CA9D707F16&timestamp=2022-06-15+11%3A51%3A06&partner_id=top-apitools&session=50000400e43kCExnqC93GWjMwiywHecjTel0ucGlNIzfxxBDwKMhUI411f20e1acnhs&format=json&sign_method=md5&product_id=1307422965 (https://api-sg.aliexpress.com/sync?app_key=24734337&method=aliexpress.offer.product.query&v=2.0&sign=A7D42DA3D532D5070CD260CA9D707F16&timestamp=2022-06-15+11%3A51%3A06&partner_id=top-apitools&session=50000400e43kCExnqC93GWjMwiywHecjTel0ucGlNIzfxxBDwKMhUI411f20e1acnhs&format=json&sign_method=md5&product_id=1307422965)

Although the the migration made the API invoking compatiable between Taobao Open Platform and New Open platform, we suggest that reading the API invoking documentation: https://open.aliexpress.com/doc/doc.htm?nodeId=27493&docId=118729#/?docId=747 (https://open.aliexpress.com/doc/doc.htm?nodeId=27493&docId=118729#/?docId=747)

**5.2 Using SDK to invoke API**

⚠️ Please notice: the future changes in APIs(whether the upgrade of existed APIs or totally new APIs) will not be reflected in the old SDK, but only in new SDK. Therefore, 2 options could be derived for developers:

1. If the developer has no willingness to integrate with the potential new features, just change the endpoint in the previous SDK to: https://api-sg.aliexpress.com/sync (https://api-sg.aliexpress.com/sync)
2. Otherwise, please upgrade to the new SDK, referred to the documentation: https://open.aliexpress.com/doc/doc.htm?nodeId=27493&docId=118729#/?docId=846 (https://open.aliexpress.com/doc/doc.htm?nodeId=27493&docId=118729#/?docId=846)

After finishing step 4 and step 5, going alive to the production environment.

# contact us

You can submit a ticket to the AEOP open platform, or contact us by email

ticket url：https://open.aliexpress.com/support/index.htm#/create?_k=z5temn (https://open.aliexpress.com/support/index.htm#/create?_k=z5temn)

open platform Email：ae.open.platform@list.alibaba-inc.com

affiliates Email：affiliates@service.alibaba.com

# FAQ

1.Do I need to register a new account on the new open platform？

You don’t need to register a new account during the migration. After we complete the data migration, you can use your existing developer account to log in to the new platform.

2.When will the new open platform be launched?

# AliExpress will launch a new open platform at the end of January and the data migration will be completed on Feb.15.


## Raw Document Detail JSON

```json
{
  "metadata": {},
  "data": {
    "enContent": "<h1>1. Background</h1><p>In order to provide AliExpress developers with more stable service, AliExpress has launched a new open platform: openservice.aliexpress.com. The previous AliExpress open platform (https://developers.aliexpress.com/en), also known as Taobao Open Platform(TOP) already offline, while the data(appkey,appsecret, etc.) of developers has been migrated to new platform.</p><p>According to this, some operations/adjustments needs to be done by developers, which will be described in the following sections. Please follow the documentation carefully, otherwise your business will be impacted.</p><h1>2. Influenced Developers</h1><ol><li data-list=\"bullet\"><span class=\"ql-ui\" contenteditable=\"false\"></span><span style=\"color: rgb(51, 51, 51);\">Commercial Developer</span></li><li data-list=\"bullet\"><span class=\"ql-ui\" contenteditable=\"false\"></span><span style=\"color: rgb(51, 51, 51);\">Self Developer</span></li><li data-list=\"bullet\"><span class=\"ql-ui\" contenteditable=\"false\"></span><span style=\"color: rgb(51, 51, 51);\">Affiliates API</span></li><li data-list=\"bullet\"><span class=\"ql-ui\" contenteditable=\"false\"></span><span style=\"color: rgb(51, 51, 51);\">Drop Shipping</span></li></ol><h1>3. Actions to be Taken by Developers</h1><p><strong style=\"color: rgb(232, 50, 60);\">Note</strong><strong>:</strong></p><p>The following steps mainly apply to the developers who have already integrated with Aliexpress in the previous open platform. For new developers, please refer to the documentation:<span style=\"color: rgb(38, 38, 38);\"> </span><a href=\"https://openservice.aliexpress.com/doc/doc.htm?spm=a2o9m.11193487.0.0.372eee0ce8HtPC&amp;nodeId=27493&amp;docId=118729#/?docId=1391\" rel=\"noopener noreferrer\" target=\"_blank\">https://openservice.aliexpress.com/doc/doc.htm?spm=a2o9m.11193487.0.0.372eee0ce8HtPC&amp;nodeId=27493&amp;docId=118729#/?docId=1391</a></p><h2>Step 1</h2><p>Login <span style=\"color: rgb(38, 38, 38);\">into: </span><a href=\"https://openservice.aliexpress.com/\" rel=\"noopener noreferrer\" target=\"_blank\">https://openservice.aliexpress.com/</a>，using account and password in previous open platform</p><h2>Step2 Fill in Profile</h2><ol><li data-list=\"bullet\"><span class=\"ql-ui\" contenteditable=\"false\"></span>Please choose the correct developer type，e.g. if you were registered as <span style=\"color: rgb(51, 51, 51);\">Commercial Developer in previous open platform, please also select Commercial developer in new open platform. Incorrect slection might influence the subsequent app creation in new open platform</span>.</li><li data-list=\"bullet\"><span class=\"ql-ui\" contenteditable=\"false\"></span>After logged in, please click the \"Profile\" button in the top-right zone, as the following picture shows.</li></ol><p><img src=\"https://ae-open-platform-public.oss-ap-southeast-1.aliyuncs.com/online/oss_48075166-7BE8-464F-B79E-F17555AD8A2F_1715066678536__vxdA.png\"></p><p>The following information needs to be filled in after choose the country/region and developer type:</p><p><br></p><h3>For Affliate developer</h3><p>Corporation：the partner type should be Affiliate (corporation）or Affiliate (individual）：refer to below</p><p><img src=\"https://intranetproxy.alipay.com/skylark/lark/0/2023/png/21756395/1678171739091-781e6a71-4f42-422e-a9a5-ca3c63066a6d.png\" width=\"754\"></p><p><img src=\"https://intranetproxy.alipay.com/skylark/lark/0/2023/png/21756395/1678171858154-10d51967-c12b-4734-a063-ea10513b3e1e.png\" width=\"755\"></p><p><img src=\"https://intranetproxy.alipay.com/skylark/lark/0/2023/png/21756395/1678171972124-106c85ca-8a72-4510-bbef-fe1a4d045786.png\" width=\"755\"></p><h2>Step 3</h2><p>Enter into APP console (<a href=\"https://openservice.aliexpress.com/app/index.htm?app/list?_k=6otm31\" rel=\"noopener noreferrer\" target=\"_blank\">https://openservice.aliexpress.com/app/index.htm?app/list?_k=6otm31</a>), and check whether the appkey and appsecret have been migrated successfully.</p><p><span style=\"color: rgb(232, 50, 60);\">Notice: Please do not make any further modification before finishing step 4 and step 5.</span></p><h2>Step 4 Authorization Process Upgrade(Obtain token)</h2><p>The way to obtain the token has changed a bit, compared with Taobao Open Platform.</p><p>Please refer to the documentation: <a href=\"https://openservice.aliexpress.com/doc/doc.htm#/?docId=1364\" rel=\"noopener noreferrer\" target=\"_blank\">https://openservice.aliexpress.com/doc/doc.htm#/?docId=1364</a></p><h2>Step 5 API Invocation Process Upgrade</h2><h3>5.1 Using pure http to invoke API (after Mar.1st)</h3><p>Change the endpoint to <a href=\"https://openservice.aliexpress.com/doc/api.htm?api?cid=3&amp;path=/auth/token/security/create&amp;methodType=GET/POST\" rel=\"noopener noreferrer\" target=\"_blank\">https://openservice.aliexpress.com/doc/api.htm?api?cid=3&amp;path=/auth/token/security/create&amp;methodType=GET/POST</a></p><p>Make sure the replacement is made in correct way.</p><p><strong>Example:</strong></p><p>Before replacement:</p><p><a href=\"http://gw.api.taobao.com/router/rest?app_key=24734337&amp;method=aliexpress.offer.product.query&amp;v=2.0&amp;sign=7E63D24D8B28800B94FC151436DFEE7A&amp;timestamp=2022-06-15+11%3A54%3A52&amp;partner_id=top-apitools&amp;session=50000400e43kCExnqC93GWjMwiywHecjTel0ucGlNIzfxxBDwKMhUI411f20e1acnhs&amp;format=json&amp;sign_method=md5&amp;product_id=1307422965\" rel=\"noopener noreferrer\" target=\"_blank\">http://gw.api.taobao.com/router/rest?app_key=24734337&amp;method=aliexpress.offer.product.query&amp;v=2.0&amp;sign=7E63D24D8B28800B94FC151436DFEE7A&amp;timestamp=2022-06-15+11%3A54%3A52&amp;partner_id=top-apitools&amp;session=50000400e43kCExnqC93GWjMwiywHecjTel0ucGlNIzfxxBDwKMhUI411f20e1acnhs&amp;format=json&amp;sign_method=md5&amp;product_id=1307422965</a></p><p><br></p><p>After replacement:</p><p><a href=\"https://api-sg.aliexpress.com/sync?app_key=24734337&amp;method=aliexpress.offer.product.query&amp;v=2.0&amp;sign=A7D42DA3D532D5070CD260CA9D707F16&amp;timestamp=2022-06-15+11%3A51%3A06&amp;partner_id=top-apitools&amp;session=50000400e43kCExnqC93GWjMwiywHecjTel0ucGlNIzfxxBDwKMhUI411f20e1acnhs&amp;format=json&amp;sign_method=md5&amp;product_id=1307422965\" rel=\"noopener noreferrer\" target=\"_blank\">https://api-sg.aliexpress.com/sync?app_key=24734337&amp;method=aliexpress.offer.product.query&amp;v=2.0&amp;sign=A7D42DA3D532D5070CD260CA9D707F16&amp;timestamp=2022-06-15+11%3A51%3A06&amp;partner_id=top-apitools&amp;session=50000400e43kCExnqC93GWjMwiywHecjTel0ucGlNIzfxxBDwKMhUI411f20e1acnhs&amp;format=json&amp;sign_method=md5&amp;product_id=1307422965</a></p><p><br></p><p>Although the the migration made the API invoking compatiable between Taobao Open Platform and New Open platform, we suggest that reading the API invoking documentation: <a href=\"https://openservice.aliexpress.com/doc/doc.htm?nodeId=27493&amp;docId=118729#/?docId=1389\" rel=\"noopener noreferrer\" target=\"_blank\">https://openservice.aliexpress.com/doc/doc.htm?nodeId=27493&amp;docId=118729#/?docId=1389</a></p><p><strong>5.2 Using SDK to invoke API</strong></p><p>⚠️ <span style=\"color: rgb(223, 42, 63);\">Please notice: the future changes in APIs(whether the upgrade of existed APIs or totally new APIs) will not be reflected in the old SDK, but only in new SDK. </span>Therefore, 2 options could be derived for developers:</p><ol><li data-list=\"bullet\"><span class=\"ql-ui\" contenteditable=\"false\"></span>If the developer has no willingness to integrate with the potential new features, just change the endpoint in the previous SDK to: <a href=\"https://openservice.aliexpress.com/doc/api.htm?api?cid=3&amp;path=/auth/token/security/create&amp;methodType=GET/POST\" rel=\"noopener noreferrer\" target=\"_blank\">https://openservice.aliexpress.com/doc/api.htm?api?cid=3&amp;path=/auth/token/security/create&amp;methodType=GET/POST</a></li></ol><p>Otherwise, please upgrade to the new SDK, referred to the documentation: <a href=\"https://openservice.aliexpress.com/doc/doc.htm?nodeId=27493&amp;docId=118729#/?docId=1390\" rel=\"noopener noreferrer\" target=\"_blank\">https://openservice.aliexpress.com/doc/doc.htm?nodeId=27493&amp;docId=118729#/?docId=1390</a></p><p>After finishing step 4 and step 5, going alive to the production environment.</p><p><br></p><h1>contact us</h1><p>You can submit a ticket to the AEOP open platform, or contact us by email</p><p><br></p><p>ticket url：<a href=\"https://openservice.aliexpress.com/support/index.htm?myTicket?_k=qwzbnv\" rel=\"noopener noreferrer\" target=\"_blank\">https://openservice.aliexpress.com/support/index.htm?myTicket?_k=qwzbnv</a></p><p><br></p><p><span style=\"color: rgb(0, 0, 0);\">affiliates Email：affiliates@service.alibaba.com</span></p><p><br></p><h1>FAQ</h1><p>1.Do I need to register a new account on the new open platform？</p><p>You don’t need to register a new account during the migration. After we complete the data migration, you can use your existing developer account to log in to the new platform.</p>",
    "cnTags": [],
    "cnTitle": "[Important] Aliexpress Open Platform Developers Notice",
    "gmtModified": 1746503225000,
    "author": "牧友",
    "cnContent": "<h1>1. Background</h1><p>In order to provide AliExpress developers with more stable service, AliExpress has launched a new open platform: openservice.aliexpress.com. The previous AliExpress open platform (<a href=\"https://developers.aliexpress.com/en),\" rel=\"noopener noreferrer\" target=\"_blank\">https://developers.aliexpress.com/en)</a>, also known as Taobao Open Platform(TOP) will be gradually offline within one month, while the data(appkey,appsecret, etc.) of developers will be migrated to the new platform.</p><p>According to this, some operations/adjustments needs to be done by developers, which will be described in the following sections. Please follow the documentation carefully, otherwise your business will be impacted.</p><h1>2. Influenced Developers</h1><ol><li data-list=\"bullet\"><span class=\"ql-ui\" contenteditable=\"false\"></span><span style=\"color: rgb(51, 51, 51);\">Commercial Developer</span></li><li data-list=\"bullet\"><span class=\"ql-ui\" contenteditable=\"false\"></span><span style=\"color: rgb(51, 51, 51);\">Self Developer</span></li><li data-list=\"bullet\"><span class=\"ql-ui\" contenteditable=\"false\"></span><span style=\"color: rgb(51, 51, 51);\">Affiliates API</span></li><li data-list=\"bullet\"><span class=\"ql-ui\" contenteditable=\"false\"></span><span style=\"color: rgb(51, 51, 51);\">Drop Shipping</span></li></ol><h1>3. Actions to be Taken by Developers</h1><p><strong style=\"color: rgb(232, 50, 60);\">Note</strong><strong>:</strong></p><p>The following steps mainly apply to the developers who have already integrated with Aliexpress in the previous open platform. For new developers, please refer to the documentation:<span style=\"color: rgb(38, 38, 38);\"> </span><a href=\"https://open.aliexpress.com/doc/doc.htm?nodeId=27493&amp;docId=118729#/?docId=727\" rel=\"noopener noreferrer\" target=\"_blank\">https://open.aliexpress.com/doc/doc.htm?nodeId=27493&amp;docId=118729#/?docId=727</a></p><h2>Step 1</h2><p>Login <span style=\"color: rgb(38, 38, 38);\">into: </span><a href=\"https://api-sg.aliexpress.com/oauth/authorize?response_type=code&amp;client_id=500054&amp;redirect_uri=https%3A%2F%2Fmember.aliexpress.com%2Fuser%2Fae-login%3Ftraffic%3Disv%26redirect%3Dhttps%253A%252F%252Fopen.aliexpress.com%252F&amp;locale=en_US\" rel=\"noopener noreferrer\" target=\"_blank\">https://open.aliexpress.com/</a>，using account and password in previous open platform</p><h2>Step2 Fill in Profile</h2><ol><li data-list=\"bullet\"><span class=\"ql-ui\" contenteditable=\"false\"></span>Please choose the correct developer type，e.g. if you were registered as <span style=\"color: rgb(51, 51, 51);\">Commercial Developer in previous open platform, please also select Commercial developer in new open platform. Incorrect slection might influence the subsequent app creation in new open platform</span>.</li><li data-list=\"bullet\"><span class=\"ql-ui\" contenteditable=\"false\"></span>After logged in, please click the \"Profile\" button in the top-right zone, as the following picture shows.</li></ol><p><img src=\"https://intranetproxy.alipay.com/skylark/lark/0/2023/png/21756395/1678260820889-a7e1a80c-855e-4f0f-9f41-308ed09d0ff1.png\" width=\"1262\"></p><p>The folowing information needs to be filled in after choose the country/region and developer type:</p><p><br></p><h3>（1）For <span style=\"color: rgb(51, 51, 51);\">Commercial Developer &amp;&amp; Self Developer</span></h3><p><img src=\"https://intranetproxy.alipay.com/skylark/lark/0/2023/png/21756395/1678171451177-cad325d7-65cb-47ee-b9f0-89f55eb43135.png\" width=\"752\"></p><p><img src=\"https://intranetproxy.alipay.com/skylark/lark/0/2023/png/21756395/1678171615432-a26a9d4f-2f2b-43d1-a62f-1e9bcc42c0a1.png\" width=\"754\"></p><p><img src=\"https://intranetproxy.alipay.com/skylark/lark/0/2023/png/21756395/1678171682295-25ee37e9-4d78-4729-906a-5d96bde80f01.png\" width=\"755\"></p><p><br></p><h3>（2）For Affliate or Dropshipping developer</h3><p>Corporation：content of form is same with (1)，the partner type should be Affiliate (corporation）or Dropshipping (corporation）</p><p>Affiliate (individual）or Dropshipping (individual）：refer to below</p><p><img src=\"https://intranetproxy.alipay.com/skylark/lark/0/2023/png/21756395/1678171739091-781e6a71-4f42-422e-a9a5-ca3c63066a6d.png\" width=\"754\"></p><p><img src=\"https://intranetproxy.alipay.com/skylark/lark/0/2023/png/21756395/1678171858154-10d51967-c12b-4734-a063-ea10513b3e1e.png\" width=\"755\"></p><p><img src=\"https://intranetproxy.alipay.com/skylark/lark/0/2023/png/21756395/1678171972124-106c85ca-8a72-4510-bbef-fe1a4d045786.png\" width=\"755\"></p><h2>Step 3</h2><p>Enter into APP console (<a href=\"https://open.aliexpress.com/app/index.htm#/app/list?_k=3pqlnn\" rel=\"noopener noreferrer\" target=\"_blank\">https://open.aliexpress.com/app/index.htm#/app/list?_k=3pqlnn</a>), and check whether the appkey and appsecret have been migrated successfully.</p><p><span style=\"color: rgb(232, 50, 60);\">Notice: Please do not make any further modification before finishing step 4 and step 5.</span></p><h2>Step 4 Authorization Process Upgrade(Obtain token)</h2><p>The way to obtain the token has changed a bit, compared with Taobao Open Platform.</p><p>Please refer to the documentation: <a href=\"https://open.aliexpress.com/doc/doc.htm?nodeId=27493&amp;docId=118729#/?docId=730\" rel=\"noopener noreferrer\" target=\"_blank\">https://open.aliexpress.com/doc/doc.htm?nodeId=27493&amp;docId=118729#/?docId=730</a></p><h2>Step 5 API Invocation Process Upgrade</h2><h3>5.1 Using pure http to invoke API (after Mar.1st)</h3><p>Change the endpoint to <a href=\"https://api-sg.aliexpress.com/sync\" rel=\"noopener noreferrer\" target=\"_blank\">https://api-sg.aliexpress.com/sync</a></p><p>Make sure the replacement is made in correct way.</p><p><strong>Example:</strong></p><p>Before replacement:</p><p><a href=\"http://gw.api.taobao.com/router/rest?app_key=24734337&amp;method=aliexpress.offer.product.query&amp;v=2.0&amp;sign=7E63D24D8B28800B94FC151436DFEE7A&amp;timestamp=2022-06-15+11%3A54%3A52&amp;partner_id=top-apitools&amp;session=50000400e43kCExnqC93GWjMwiywHecjTel0ucGlNIzfxxBDwKMhUI411f20e1acnhs&amp;format=json&amp;sign_method=md5&amp;product_id=1307422965\" rel=\"noopener noreferrer\" target=\"_blank\">http://gw.api.taobao.com/router/rest?app_key=24734337&amp;method=aliexpress.offer.product.query&amp;v=2.0&amp;sign=7E63D24D8B28800B94FC151436DFEE7A&amp;timestamp=2022-06-15+11%3A54%3A52&amp;partner_id=top-apitools&amp;session=50000400e43kCExnqC93GWjMwiywHecjTel0ucGlNIzfxxBDwKMhUI411f20e1acnhs&amp;format=json&amp;sign_method=md5&amp;product_id=1307422965</a></p><p><br></p><p>After replacement:</p><p><a href=\"https://api-sg.aliexpress.com/sync?app_key=24734337&amp;method=aliexpress.offer.product.query&amp;v=2.0&amp;sign=A7D42DA3D532D5070CD260CA9D707F16&amp;timestamp=2022-06-15+11%3A51%3A06&amp;partner_id=top-apitools&amp;session=50000400e43kCExnqC93GWjMwiywHecjTel0ucGlNIzfxxBDwKMhUI411f20e1acnhs&amp;format=json&amp;sign_method=md5&amp;product_id=1307422965\" rel=\"noopener noreferrer\" target=\"_blank\">https://api-sg.aliexpress.com/sync?app_key=24734337&amp;method=aliexpress.offer.product.query&amp;v=2.0&amp;sign=A7D42DA3D532D5070CD260CA9D707F16&amp;timestamp=2022-06-15+11%3A51%3A06&amp;partner_id=top-apitools&amp;session=50000400e43kCExnqC93GWjMwiywHecjTel0ucGlNIzfxxBDwKMhUI411f20e1acnhs&amp;format=json&amp;sign_method=md5&amp;product_id=1307422965</a></p><p><br></p><p>Although the the migration made the API invoking compatiable between Taobao Open Platform and New Open platform, we suggest that reading the API invoking documentation: <a href=\"https://open.aliexpress.com/doc/doc.htm?nodeId=27493&amp;docId=118729#/?docId=747\" rel=\"noopener noreferrer\" target=\"_blank\">https://open.aliexpress.com/doc/doc.htm?nodeId=27493&amp;docId=118729#/?docId=747</a></p><p><strong>5.2 Using SDK to invoke API</strong></p><p>⚠️ <span style=\"color: rgb(223, 42, 63);\">Please notice: the future changes in APIs(whether the upgrade of existed APIs or totally new APIs) will not be reflected in the old SDK, but only in new SDK. </span>Therefore, 2 options could be derived for developers:</p><ol><li data-list=\"bullet\"><span class=\"ql-ui\" contenteditable=\"false\"></span>If the developer has no willingness to integrate with the potential new features, just change the endpoint in the previous SDK to: <a href=\"https://api-sg.aliexpress.com/sync\" rel=\"noopener noreferrer\" target=\"_blank\">https://api-sg.aliexpress.com/sync</a></li><li data-list=\"bullet\"><span class=\"ql-ui\" contenteditable=\"false\"></span>Otherwise, please upgrade to the new SDK, referred to the documentation: <a href=\"https://open.aliexpress.com/doc/doc.htm?nodeId=27493&amp;docId=118729#/?docId=846\" rel=\"noopener noreferrer\" target=\"_blank\">https://open.aliexpress.com/doc/doc.htm?nodeId=27493&amp;docId=118729#/?docId=846</a></li></ol><p><br></p><p>After finishing step 4 and step 5, going alive to the production environment.</p><p><br></p><h1>contact us</h1><p>You can submit a ticket to the AEOP open platform, or contact us by email</p><p><br></p><p>ticket url：<a href=\"https://open.aliexpress.com/support/index.htm#/create?_k=z5temn\" rel=\"noopener noreferrer\" target=\"_blank\">https://open.aliexpress.com/support/index.htm#/create?_k=z5temn</a></p><p><br></p><p>open platform Email：ae.open.platform@list.alibaba-inc.com</p><p><br></p><p><span style=\"color: rgb(0, 0, 0);\">affiliates Email：affiliates@service.alibaba.com</span></p><p><br></p><h1>FAQ</h1><p>1.Do I need to register a new account on the new open platform？</p><p>You don’t need to register a new account during the migration. After we complete the data migration, you can use your existing developer account to log in to the new platform.</p><p>2.When will the new open platform be launched?</p><h1>AliExpress will launch a new open platform at the end of January and the data migration will be completed on Feb.15.</h1>",
    "gmtCreate": 1692088107000,
    "enTags": [],
    "parentId": 295,
    "enTitle": "[Important] Aliexpress Open Platform Developers Notice",
    "id": 1392,
    "lastModified": "2025-05-06 11:47:05",
    "views": 9954
  },
  "success": true,
  "httpStatus": "200",
  "errorMessage": "",
  "errorCode": "",
  "errorLevel": ""
}
```
