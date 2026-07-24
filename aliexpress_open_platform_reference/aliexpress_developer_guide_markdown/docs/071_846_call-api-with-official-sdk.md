# Call API with official SDK

- Doc ID: `846`
- Category path: Linked documents
- Latest update: 2024-03-21 15:11:13
- View count at download: 2048
- Author: 赵耀
- Source: https://openservice.aliexpress.com/doc/doc.htm#/?docId=846

SDK is automatically generated for your application and includes functions like composing request, generating encryption, response interpretation, message monitoring, and other functions. Using SDK to invoke the APIs is simple and straightforward, and it is recommended to call API with official SDK.

## Environment requirements

- JAVA SDK requires Java SE/EE 1.5 or newer version
- .Net SDK requires .NET Framework 2.0 or newer version (Windows Phone platform not supported）
- PHP SDK requires PHP 5 or newer version
- Python requires Python 3.0 or newer version

## Downloading SDK

Before you can download SDK, you need to have registered as a developer and able to login to Aliexpress Open Platform. The downloaded SDK is associated with the application.

Take the following steps to download SDK for your application:

1. Login Aliexpress Open Platform and open the **APP Console** page.

2. Click **Manage** in the App list to open the **App Overview** page.

3. In the **App Management** navigation panel, click **SDK Download**.

4. Click the **Download** button to download the SDK for the specific programming language.

## Sample Code

Here are the sample code of officical SDK,please note:

1. The service endpoint is : https://api-sg.aliexpress.com (https://api-sg.aliexpress.com/)
2. The protocol type needs to be filled in when executing the API call:
-  If it is an migrated API from the original platform, select the top protocol (Protocol.Top).The api_path of this type API use "." as separator,such as: aliexpress.solution.product.edit.
-  If it is an API newly registered on the new open platform (GOP), select the GOP protocol (Protocol.GOP).The api_path of this type API use "/" as separator,such as: /auth/token/create

 For the specific protocol of an API, please refer to the sample code on each API page. Generally speaking, the stock APIs should select the top protocol.

```
public class SampleTest {

  private IopClient iopClient;
  private String token;

	@Before
	public void init() {
		iopClient = new IopClientImpl("https://api-sg.aliexpress.com", "appkey", "secret");
		token = "token";
	}

	@Test
	public void testQuery() throws Exception {
		IopRequest iopRequest = new IopRequest("aliexpress.photobank.redefining.queryphotobankimagebypaths");
		iopRequest.setHttpMethod(Constants.METHOD_POST);
		iopRequest.addApiParameter("paths", "a.jpg");
		IopResponse rsp = iopClient.execute(iopRequest, token, Protocol.TOP);
		System.out.println(rsp.getBody());
	}

	@Test
	public void testUpload() throws Exception {
		IopRequest iopRequest = new IopRequest("aliexpress.image.redefining.uploadtempimage");
		iopRequest.setHttpMethod(Constants.METHOD_POST);
		iopRequest.addFileParameter("file_data", new FileItem("/Users/joey/a.png"));
		iopRequest.addApiParameter("src_file_name", "testFile");
		IopResponse rsp = iopClient.execute(iopRequest, token, Protocol.TOP);
		System.out.println(rsp.getBody());
	}

	@Test
	public void testGopTraditionalApi() throws Exception {
		IopRequest iopRequest = new IopRequest("/globalopen/api/get/a");
		iopRequest.setHttpMethod(Constants.METHOD_GET);
		iopRequest.addApiParameter("apiId", "1");
		IopResponse rsp = iopClient.execute(iopRequest, Protocol.GOP);
		System.out.println(rsp.getBody());
	}

	@Test
	public void testGopRestfulApi() throws Exception {
		IopRequest iopRequest = new IopRequest("/globalopen/api/getApiDsl/{region}/{env}/{apiId}");
		iopRequest.setHttpMethod(Constants.METHOD_PUT);
		iopRequest.addApiParameter("region", "global");
		iopRequest.addApiParameter("env", "PRE");
		iopRequest.addApiParameter("apiId", "1");
		IopResponse rsp = iopClient.execute(iopRequest, token, Protocol.REST_VND_2);
		System.out.println(rsp.getBody());
	}

}

```


## Chinese Content

SDK is automatically generated for your application and includes functions like composing request, generating encryption, response interpretation, message monitoring, and other functions. Using SDK to invoke the APIs is simple and straightforward, and it is recommended to call API with official SDK.

## Environment requirements

- JAVA SDK requires Java SE/EE 1.5 or newer version
- .Net SDK requires .NET Framework 2.0 or newer version (Windows Phone platform not supported）
- PHP SDK requires PHP 5 or newer version
- Python requires Python 3.0 or newer version

## Downloading SDK

Before you can download SDK, you need to have registered as a developer and able to login to Aliexpress Open Platform. The downloaded SDK is associated with the application.

Take the following steps to download SDK for your application:

1. Login Aliexpress Open Platform and open the **APP Console** page.

2. Click **Manage** in the App list to open the **App Overview** page.

3. In the **App Management** navigation panel, click **SDK Download**.

4. Click the **Download** button to download the SDK for the specific programming language.

## Sample Code

Here are the sample code of officical SDK,please note:

1. The service endpoint is : https://api-sg.aliexpress.com (https://api-sg.aliexpress.com/)
2. The protocol type needs to be filled in when executing the API call:
-  If it is an migrated API from the original platform, select the top protocol (Protocol.Top).The api_path of this type API use "." as separator,such as: aliexpress.solution.product.edit.
-  If it is an API newly registered on the new open platform (GOP), select the GOP protocol (Protocol.GOP).The api_path of this type API use "/" as separator,such as: /auth/token/create

 For the specific protocol of an API, please refer to the sample code on each API page. Generally speaking, the stock APIs should select the top protocol.

```
public class SampleTest {

  private IopClient iopClient;
  private String token;

	@Before
	public void init() {
		iopClient = new IopClientImpl("https://api-sg.aliexpress.com", "appkey", "secret");
		token = "token";
	}

	@Test
	public void testQuery() throws Exception {
		IopRequest iopRequest = new IopRequest("aliexpress.photobank.redefining.queryphotobankimagebypaths");
		iopRequest.setHttpMethod(Constants.METHOD_POST);
		iopRequest.addApiParameter("paths", "a.jpg");
		IopResponse rsp = iopClient.execute(iopRequest, token, Protocol.TOP);
		System.out.println(rsp.getBody());
	}

	@Test
	public void testUpload() throws Exception {
		IopRequest iopRequest = new IopRequest("aliexpress.image.redefining.uploadtempimage");
		iopRequest.setHttpMethod(Constants.METHOD_POST);
		iopRequest.addFileParameter("file_data", new FileItem("/Users/joey/a.png"));
		iopRequest.addApiParameter("src_file_name", "testFile");
		IopResponse rsp = iopClient.execute(iopRequest, token, Protocol.TOP);
		System.out.println(rsp.getBody());
	}

	@Test
	public void testGopTraditionalApi() throws Exception {
		IopRequest iopRequest = new IopRequest("/globalopen/api/get/a");
		iopRequest.setHttpMethod(Constants.METHOD_GET);
		iopRequest.addApiParameter("apiId", "1");
		IopResponse rsp = iopClient.execute(iopRequest, Protocol.GOP);
		System.out.println(rsp.getBody());
	}

	@Test
	public void testGopRestfulApi() throws Exception {
		IopRequest iopRequest = new IopRequest("/globalopen/api/getApiDsl/{region}/{env}/{apiId}");
		iopRequest.setHttpMethod(Constants.METHOD_PUT);
		iopRequest.addApiParameter("region", "global");
		iopRequest.addApiParameter("env", "PRE");
		iopRequest.addApiParameter("apiId", "1");
		IopResponse rsp = iopClient.execute(iopRequest, token, Protocol.REST_VND_2);
		System.out.println(rsp.getBody());
	}

}

```


## Raw Document Detail JSON

```json
{
  "metadata": {},
  "data": {
    "enContent": "<p data-spm-anchor-id=\"0.0.0.i546.5e372289g3VDyF\"><span style=\"color: rgb(61, 65, 69);\">SDK is automatically generated for your application and includes functions like composing request, generating encryption, response interpretation, message monitoring, and other functions. Using SDK to invoke the APIs is simple and straightforward, and it is recommended to call API with official SDK.</span></p><h2><span style=\"color: rgb(51, 51, 51);\">Environment requirements</span></h2><ul><li><span style=\"font-size: 14px; color: rgb(51, 51, 51);\">JAVA SDK requires Java SE/EE 1.5 or newer version</span></li><li><span style=\"font-size: 14px; color: rgb(51, 51, 51);\">.Net SDK requires .NET Framework 2.0 or newer version (Windows Phone platform not supported）</span></li><li><span style=\"font-size: 14px; color: rgb(51, 51, 51);\">PHP SDK requires PHP 5 or newer version</span></li><li><span style=\"font-size: 14px; color: rgb(51, 51, 51);\" data-spm-anchor-id=\"0.0.0.i547.5e372289g3VDyF\">Python requires Python 3.0 or newer version</span></li></ul><h2><span style=\"color: rgb(51, 51, 51);\">Downloading SDK</span></h2><p><span style=\"color: rgb(61, 65, 69);\">Before you can download SDK, you need to have registered as a developer and able to login to Aliexpress Open Platform. The downloaded SDK is associated with the application.</span></p><p><span style=\"color: rgb(61, 65, 69);\">Take the following steps to download SDK for your application:</span></p><p><span style=\"color: rgb(61, 65, 69);\">1. Login Aliexpress Open Platform and open the </span><strong style=\"color: rgb(61, 65, 69);\">APP Console</strong><span style=\"color: rgb(61, 65, 69);\"> page.</span></p><p>2. Click <strong style=\"color: rgb(61, 65, 69);\">Manage</strong><span style=\"color: rgb(61, 65, 69);\"> in the App list to open the </span><strong style=\"color: rgb(61, 65, 69);\">App Overview</strong><span style=\"color: rgb(61, 65, 69);\"> page.</span></p><p>3. In the <strong style=\"color: rgb(61, 65, 69);\">App Management</strong><span style=\"color: rgb(61, 65, 69);\"> navigation panel, click </span><strong style=\"color: rgb(61, 65, 69);\">SDK Download</strong><span style=\"color: rgb(61, 65, 69);\">.</span></p><p>4. Click the <strong style=\"color: rgb(61, 65, 69);\">Download</strong><span style=\"color: rgb(61, 65, 69);\"> button to download the SDK for the specific programming language.</span></p><h2><span style=\"color: rgb(61, 65, 69);\">Sample Code</span></h2><p><span style=\"color: rgb(31, 38, 51);\">Here are the sample code of officical SDK,please note:</span></p><ol><li><span style=\"font-size: 14px; color: rgb(31, 38, 51);\">The service endpoint is : </span><a href=\"https://api-sg.aliexpress.com/\" rel=\"noopener noreferrer\" target=\"_blank\">https://api-sg.aliexpress.com</a></li><li>The protocol type needs to be filled in when executing the API call:</li></ol><ul><li> If it is an migrated API from the original platform, select the top protocol (Protocol.Top).The api_path of this type API use \".\" as separator,such as: aliexpress.solution.product.edit.</li><li data-spm-anchor-id=\"0.0.0.i545.5e372289g3VDyF\"> If it is an API newly registered on the new open platform (GOP), select the GOP protocol (Protocol.GOP).The api_path of this type API use \"/\" as separator,such as: /auth/token/create</li></ul><p data-spm-anchor-id=\"0.0.0.i544.5e372289g3VDyF\"> For the specific protocol of an API, please refer to the sample code on each API page. Generally speaking, the stock APIs should select the top protocol.</p><pre class=\"ql-syntax\" spellcheck=\"false\">public class SampleTest {\n\n  private IopClient iopClient;\n  private String token;\n\n\t@Before\n\tpublic void init() {\n\t\tiopClient = new IopClientImpl(\"https://api-sg.aliexpress.com\", \"appkey\", \"secret\");\n\t\ttoken = \"token\";\n\t}\n\n\t@Test\n\tpublic void testQuery() throws Exception {\n\t\tIopRequest iopRequest = new IopRequest(\"aliexpress.photobank.redefining.queryphotobankimagebypaths\");\n\t\tiopRequest.setHttpMethod(Constants.METHOD_POST);\n\t\tiopRequest.addApiParameter(\"paths\", \"a.jpg\");\n\t\tIopResponse rsp = iopClient.execute(iopRequest, token, Protocol.TOP);\n\t\tSystem.out.println(rsp.getBody());\n\t}\n\n\t@Test\n\tpublic void testUpload() throws Exception {\n\t\tIopRequest iopRequest = new IopRequest(\"aliexpress.image.redefining.uploadtempimage\");\n\t\tiopRequest.setHttpMethod(Constants.METHOD_POST);\n\t\tiopRequest.addFileParameter(\"file_data\", new FileItem(\"/Users/joey/a.png\"));\n\t\tiopRequest.addApiParameter(\"src_file_name\", \"testFile\");\n\t\tIopResponse rsp = iopClient.execute(iopRequest, token, Protocol.TOP);\n\t\tSystem.out.println(rsp.getBody());\n\t}\n    \n    \n\t@Test\n\tpublic void testGopTraditionalApi() throws Exception {\n\t\tIopRequest iopRequest = new IopRequest(\"/globalopen/api/get/a\");\n\t\tiopRequest.setHttpMethod(Constants.METHOD_GET);\n\t\tiopRequest.addApiParameter(\"apiId\", \"1\");\n\t\tIopResponse rsp = iopClient.execute(iopRequest, Protocol.GOP);\n\t\tSystem.out.println(rsp.getBody());\n\t}\n    \n\t@Test\n\tpublic void testGopRestfulApi() throws Exception {\n\t\tIopRequest iopRequest = new IopRequest(\"/globalopen/api/getApiDsl/{region}/{env}/{apiId}\");\n\t\tiopRequest.setHttpMethod(Constants.METHOD_PUT);\n\t\tiopRequest.addApiParameter(\"region\", \"global\");\n\t\tiopRequest.addApiParameter(\"env\", \"PRE\");\n\t\tiopRequest.addApiParameter(\"apiId\", \"1\");\n\t\tIopResponse rsp = iopClient.execute(iopRequest, token, Protocol.REST_VND_2);\n\t\tSystem.out.println(rsp.getBody());\n\t}\n\n}\n</pre>",
    "cnTags": [],
    "cnTitle": "Call API with official SDK",
    "gmtModified": 1711005073000,
    "author": "赵耀",
    "cnContent": "<p><span style=\"color: rgb(61, 65, 69);\">SDK is automatically generated for your application and includes functions like composing request, generating encryption, response interpretation, message monitoring, and other functions. Using SDK to invoke the APIs is simple and straightforward, and it is recommended to call API with official SDK.</span></p><h2><span style=\"color: rgb(51, 51, 51);\">Environment requirements</span></h2><ul><li><span style=\"color: rgb(51, 51, 51); font-size: 14px;\">JAVA SDK requires Java SE/EE 1.5 or newer version</span></li><li><span style=\"color: rgb(51, 51, 51); font-size: 14px;\">.Net SDK requires .NET Framework 2.0 or newer version (Windows Phone platform not supported）</span></li><li><span style=\"color: rgb(51, 51, 51); font-size: 14px;\">PHP SDK requires PHP 5 or newer version</span></li><li><span style=\"color: rgb(51, 51, 51); font-size: 14px;\">Python requires Python 3.0 or newer version</span></li></ul><h2><span style=\"color: rgb(51, 51, 51);\">Downloading SDK</span></h2><p><span style=\"color: rgb(61, 65, 69);\">Before you can download SDK, you need to have registered as a developer and able to login to Aliexpress Open Platform. The downloaded SDK is associated with the application.</span></p><p><span style=\"color: rgb(61, 65, 69);\">Take the following steps to download SDK for your application:</span></p><p><span style=\"color: rgb(61, 65, 69);\">1. Login Aliexpress Open Platform and open the </span><strong style=\"color: rgb(61, 65, 69);\">APP Console</strong><span style=\"color: rgb(61, 65, 69);\"> page.</span></p><p>2. Click <strong style=\"color: rgb(61, 65, 69);\">Manage</strong><span style=\"color: rgb(61, 65, 69);\"> in the App list to open the </span><strong style=\"color: rgb(61, 65, 69);\">App Overview</strong><span style=\"color: rgb(61, 65, 69);\"> page.</span></p><p>3. In the <strong style=\"color: rgb(61, 65, 69);\">App Management</strong><span style=\"color: rgb(61, 65, 69);\"> navigation panel, click </span><strong style=\"color: rgb(61, 65, 69);\">SDK Download</strong><span style=\"color: rgb(61, 65, 69);\">.</span></p><p>4. Click the <strong style=\"color: rgb(61, 65, 69);\">Download</strong><span style=\"color: rgb(61, 65, 69);\"> button to download the SDK for the specific programming language.</span></p><h2><span style=\"color: rgb(61, 65, 69);\">Sample Code</span></h2><p><span style=\"color: rgb(31, 38, 51);\">Here are the sample code of officical SDK,please note:</span></p><ol><li><span style=\"color: rgb(31, 38, 51); font-size: 14px;\">The service endpoint is : </span><a href=\"https://api-sg.aliexpress.com/\" rel=\"noopener noreferrer\" target=\"_blank\">https://api-sg.aliexpress.com</a></li><li>The protocol type needs to be filled in when executing the API call:</li></ol><ul><li> If it is an migrated API from the original platform, select the top protocol (Protocol.Top).The api_path of this type API use \".\" as separator,such as: aliexpress.solution.product.edit.</li><li> If it is an API newly registered on the new open platform (GOP), select the GOP protocol (Protocol.GOP).The api_path of this type API use \"/\" as separator,such as: /auth/token/create</li></ul><p> For the specific protocol of an API, please refer to the sample code on each API page. Generally speaking, the stock APIs should select the top protocol.</p><pre class=\"ql-syntax\" spellcheck=\"false\">public class SampleTest {\n\n  private IopClient iopClient;\n  private String token;\n\n\t@Before\n\tpublic void init() {\n\t\tiopClient = new IopClientImpl(\"https://api-sg.aliexpress.com\", \"appkey\", \"secret\");\n\t\ttoken = \"token\";\n\t}\n\n\t@Test\n\tpublic void testQuery() throws Exception {\n\t\tIopRequest iopRequest = new IopRequest(\"aliexpress.photobank.redefining.queryphotobankimagebypaths\");\n\t\tiopRequest.setHttpMethod(Constants.METHOD_POST);\n\t\tiopRequest.addApiParameter(\"paths\", \"a.jpg\");\n\t\tIopResponse rsp = iopClient.execute(iopRequest, token, Protocol.TOP);\n\t\tSystem.out.println(rsp.getBody());\n\t}\n\n\t@Test\n\tpublic void testUpload() throws Exception {\n\t\tIopRequest iopRequest = new IopRequest(\"aliexpress.image.redefining.uploadtempimage\");\n\t\tiopRequest.setHttpMethod(Constants.METHOD_POST);\n\t\tiopRequest.addFileParameter(\"file_data\", new FileItem(\"/Users/joey/a.png\"));\n\t\tiopRequest.addApiParameter(\"src_file_name\", \"testFile\");\n\t\tIopResponse rsp = iopClient.execute(iopRequest, token, Protocol.TOP);\n\t\tSystem.out.println(rsp.getBody());\n\t}\n    \n    \n\t@Test\n\tpublic void testGopTraditionalApi() throws Exception {\n\t\tIopRequest iopRequest = new IopRequest(\"/globalopen/api/get/a\");\n\t\tiopRequest.setHttpMethod(Constants.METHOD_GET);\n\t\tiopRequest.addApiParameter(\"apiId\", \"1\");\n\t\tIopResponse rsp = iopClient.execute(iopRequest, Protocol.GOP);\n\t\tSystem.out.println(rsp.getBody());\n\t}\n    \n\t@Test\n\tpublic void testGopRestfulApi() throws Exception {\n\t\tIopRequest iopRequest = new IopRequest(\"/globalopen/api/getApiDsl/{region}/{env}/{apiId}\");\n\t\tiopRequest.setHttpMethod(Constants.METHOD_PUT);\n\t\tiopRequest.addApiParameter(\"region\", \"global\");\n\t\tiopRequest.addApiParameter(\"env\", \"PRE\");\n\t\tiopRequest.addApiParameter(\"apiId\", \"1\");\n\t\tIopResponse rsp = iopClient.execute(iopRequest, token, Protocol.REST_VND_2);\n\t\tSystem.out.println(rsp.getBody());\n\t}\n\n}\n</pre>",
    "gmtCreate": 1650955229000,
    "enTags": [],
    "parentId": 217,
    "enTitle": "Call API with official SDK",
    "id": 846,
    "lastModified": "2024-03-21 15:11:13",
    "views": 2048
  },
  "success": true,
  "httpStatus": "200",
  "errorMessage": "",
  "errorCode": "",
  "errorLevel": ""
}
```
