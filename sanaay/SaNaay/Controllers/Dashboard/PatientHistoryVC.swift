//
//  PatientHistoryVC.swift
//  SaNaay
//
//  Created by DEEPAK JAIN on 22/07/24.
//

import UIKit
import Alamofire
import SafariServices
import WebKit

class PatientHistoryVC: UIViewController, WKNavigationDelegate, SFSafariViewControllerDelegate, WKUIDelegate, delegate_selection_Action {
    
    var str_pdf_name = ""
    var arr_Data = [PatientListDataResponse?]()
    @IBOutlet weak var tbl_view: UITableView!
    @IBOutlet weak var view_SearchBG: UIView!
    @IBOutlet weak var txt_SearchBar: UISearchBar!
    @IBOutlet weak var view_NoDataBG: UIView!
    @IBOutlet weak var btn_EditPatient: UIButton!
    @IBOutlet weak var btn_EditPrakriti: UIControl!
    @IBOutlet weak var constraint_view_Search_HEIGHT: NSLayoutConstraint!
    
    @IBOutlet weak var webView_iPad: WKWebView!
    var documentInteractionController: UIDocumentInteractionController?
    
    private let viewModel: RegisterViewModel = RegisterViewModel()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.view_NoDataBG.isHidden = true
        ARBleManager.shareInstance.isBluetoothPermissionGiven(fromVC: self)
        
        
        //Register Table Cell
        self.tbl_view.register(nibWithCellClass: patientlistTableCell.self)
        
        self.callAPIforPatientHistoryList()
    }
    
    /*
     // MARK: - Navigation
     
     // In a storyboard-based application, you will often want to do a little preparation before navigation
     override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
     // Get the new view controller using segue.destination.
     // Pass the selected object to the new view controller.
     }
     */
    
    // MARK: - UIButton Action
    @IBAction func btn_Back_Action(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
    
    @IBAction func btn_bookAppointment_Action(_ sender: UIButton) {
        let vc = ScheduleAppoinmentVC.instantiate(fromAppStoryboard: .Dashboard)
        vc.dic_response = appDelegate.dic_patient_response
        vc.screenForm = .bookappointment
        vc.from_patientHistory = true
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
    @IBAction func btn_retest_Now_Action(_ sender: UIButton) {
        self.openPopup()
        
//        let vc = AddHealthComplainVC.instantiate(fromAppStoryboard: .Dashboard)
//        vc.screenFrom = .retest_now
//        vc.str_patientID = self.pateitnID
//        vc.dic_response = appDelegate.dic_patient_response
//        self.navigationController?.pushViewController(vc, animated: true)
    }
    
    @IBAction func btn_Edit_Patient_Action(_ sender: UIButton) {
        let obj = Story_Dashboard.instantiateViewController(withIdentifier: "AddPatientVC") as! AddPatientVC
        obj.screenFrom = ScreenType.edit_patient
        self.navigationController?.pushViewController(obj, animated: true)
    }
    
    @IBAction func btn_Edit_Prakriti_Action(_ sender: UIButton) {
        if self.arr_Data.count != 0 {
            let obj = EditPrakritiVC.instantiate(fromAppStoryboard: .Assessment)
            obj.is_EditPrakriti = true
            obj.str_EditPrakriti_ID = self.arr_Data[0]?.id ?? ""
            self.navigationController?.pushViewController(obj, animated: true)
        }
    }
    
    
    func doneClicked_Action(_ isClicked: Bool, fromScreen: ScreenType, str_type: String) {
        
    }
    
    func openPopup() {
        let objDialouge = ChooseOptionDialouge(nibName:"ChooseOptionDialouge", bundle:nil)
        objDialouge.delegate = self
        self.addChild(objDialouge)
        objDialouge.view.frame = CGRect.init(x: 0, y: 0, width: screenWidth, height: screenHeight)
        self.view.addSubview((objDialouge.view)!)
        objDialouge.didMove(toParent: self)
    }
    
    func aggravation_Action(_ isClicked: Bool, aggravation_type: String) {
        if isClicked {
            if aggravation_type == "naadi_assessment" {
                self.callAPIforPatientDignosis()
            }
            else {
                let vc = AddHealthComplainVC.instantiate(fromAppStoryboard: .Dashboard)
                vc.screenFrom = .retest_now
                vc.dic_response = appDelegate.dic_patient_response
                self.navigationController?.pushViewController(vc, animated: true)
            }
        }
    }
    
}

    //MARK: - API CALL
extension PatientHistoryVC {
    
    func showToastMsg(_ appointment: Bool = false) {
        if appointment {
            self.view.makeToast("Appointment added successfully")
        }
        else {
            self.view.makeToast("Prakriti changes successfully")
        }
    }
    
    func callAPIforPatientHistoryList() {
        if Connectivity.isConnectedToInternet {
            ShowProgressHud(message: AppMessage.plzWait)
            
            let params = ["user_id": appDelegate.dic_patient_response?.user_id ?? ""]
            
            self.viewModel.getPatientList_API(body: params, endpoint: APIEndpoints.patient_history) { status, result, error in
                switch status {
                case .loading:
                    break
                case .success:
                    DismissProgressHud()
                    if result?.status == "success" {
                        guard let dataaa = result?.data else {
                            return
                        }
                        debugPrint(dataaa)
                        self.arr_Data = dataaa
                        self.view_NoDataBG.isHidden = self.arr_Data.count == 0 ? false : true
                        self.tbl_view.reloadData()
                        
                    }
                    else {
                        guard let msgg = result?.message else {
                            return
                        }
                        self.view.makeToast(msgg)
                    }
                    break
                case .error:
                    DismissProgressHud()
                    break
                }
            }
        }else {
            DismissProgressHud()
            self.view.makeToast(AppMessage.no_internet)
        }
    }
    
    
    func callAPIforPatientDignosis() {
        if Connectivity.isConnectedToInternet {
            ShowProgressHud(message: AppMessage.plzWait)

            let urlString = BASE_URL +  APIEndpoints.PatientDiagnosis.rawValue

            let param = ["patient_id": "",
                         "daily_routine": "",
                         "family_history": "",
                         "personal_history": "",
                         "health_complaints": "",
                         "patient_investigation": "",
                         "user_id": appDelegate.dic_patient_response?.user_id ?? ""] as [String : Any]
            
            Alamofire.request(urlString, method: .post, parameters: param, encoding:URLEncoding.default, headers: Utils.apiCallHeaders).validate().responseJSON(queue: DispatchQueue.main, options: JSONSerialization.ReadingOptions.allowFragments)  { [weak self] response in
                guard let `self` = self else {
                    return
                }
                switch response.result {
                case .success(let value):
                    print(response)
                    guard let dicResponse = (value as? [String: Any]) else {
                        DispatchQueue.main.async(execute: {
                            DismissProgressHud()
                        })
                        return
                    }

                    if dicResponse["status"] as? String == "error" {
                        DispatchQueue.main.async(execute: {
                            DismissProgressHud()
                            Utils.showAlert(withMessage: dicResponse["message"] as? String ?? "Something went wrong, please try again")
                        })
                        return
                    }

                    let dic_result = dicResponse["data"] as? [String: Any] ?? [:]
                    var strPatientID = dic_result["patient_id"] as? String ?? ""
                    if strPatientID == "" {
                        strPatientID = "\(dic_result["patient_id"] as? Int ?? 0)"
                    }
                    appDelegate.dic_patient_response?.patient_id = strPatientID
                    
                    appDelegate.dic_patient_response?.assessment_mode = "naadi_assessment"
                    
                    let vc = SelectVikritiTest.instantiate(fromAppStoryboard: .Assessment)
                    vc.is_showingSaNaaYOnly = true
                    self.navigationController?.pushViewController(vc, animated: true)
                    
                    DispatchQueue.main.async(execute: {
                        DismissProgressHud()
                    })
                    
                case .failure(let error):
                    print(error)
                    Utils.showAlertOkController(title: "", message: error.localizedDescription, buttons: ["Ok"]) { success in
                    }
                }
                DispatchQueue.main.async(execute: {
                    DismissProgressHud()
                })
            }
        } else {
            Utils.showAlertOkController(title: "", message: AppMessage.no_internet, buttons: ["Ok"]) { success in
            }
        }
    }
}

    //MARK: - UITableView Delegste Datasourcr Method
extension PatientHistoryVC: UITableViewDelegate, UITableViewDataSource, UIDocumentInteractionControllerDelegate {
    
    func numberOfSections(in tableView: UITableView) -> Int {
        return 1
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return self.arr_Data.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        
        let cell = tableView.dequeueReusableCell(withIdentifier: "patientlistTableCell", for: indexPath) as! patientlistTableCell
        cell.selectionStyle = .none
        cell.btn_delete.isHidden = true
        
        let dic_detail = self.arr_Data[indexPath.row]
        cell.lbl_Name.text = dic_detail?.patient_name ?? ""
        cell.lbl_Aggravation.font = UIFont.AppFontMedium(15)
        cell.lbl_Aggravation.text = (dic_detail?.vikriti ?? "-") == "" ? "Test not done" : dic_detail?.vikriti ?? "Test not done"
        cell.lbl_LastVisited.text = "Last visited at \(dic_detail?.visit_time ?? "")"
        
        let straggravition = dic_detail?.vikriti ?? ""
        
        if straggravition.lowercased() == "pitta" {
            cell.constraint_img_Height.constant = 20
            cell.img_Aggravation.image = UIImage.init(named: "icon_pitta")
            cell.view_Aggravation_BG.backgroundColor = UIColor.init(hex: "FFEEC3")
        }
        else if straggravition.lowercased() == "vata" {
            cell.constraint_img_Height.constant = 20
            cell.img_Aggravation.image = UIImage.init(named: "icon_vata")
            cell.view_Aggravation_BG.backgroundColor = UIColor.init(hex: "D0DFFF")
        }
        else {
            cell.img_Aggravation.image = UIImage.init(named: "icon_kapha")
            cell.view_Aggravation_BG.backgroundColor = (dic_detail?.vikriti ?? "-") == "" ? UIColor.clear : UIColor.init(hex: "E8FFB4")
            
            if straggravition == "" {
                cell.img_Aggravation.image = nil
                cell.constraint_img_Height.constant = 0
                cell.view_Aggravation_BG.backgroundColor = .clear
                cell.lbl_Aggravation.font = UIFont.AppFontRegular(14)
            }
            else {
                cell.constraint_img_Height.constant = 20
            }
        }
        
        
        
        return cell
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return UITableView.automaticDimension
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let str_Vikriti = self.arr_Data[indexPath.row]?.vikriti ?? "-"
        let str_report = self.arr_Data[indexPath.row]?.report_link ?? ""
        //str_report = str_report.replacingOccurrences(of: "ViewResult", with: "ViewResultios")//Temp added
        if str_Vikriti != "" {
            
            if str_report != "" {
                let arr_pdfname = str_report.components(separatedBy: "/")
                self.str_pdf_name = "sanaay_d_report_\(arr_pdfname.last ?? "1").pdf"
                
                ShowProgressHud(message: AppMessage.repoerLoading)
                self.webView_iPad.uiDelegate = self
                self.webView_iPad.navigationDelegate = self
                self.webView_iPad.accessibilityValue = str_report
                
                DispatchQueue.main.async {
                    if let url = URL(string: str_report) {
                        let request = URLRequest(url: url)
                        self.webView_iPad.load(request)
                    }
                    else {
                        DismissProgressHud()
                    }
                }
                
            }
            else {
                self.view.makeToast("Something went wrong please retest again")
            }
        }
    }
    
    //MARK: - WEB VIEW DELEGATE
    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {

//        DispatchQueue.main.asyncAfter(deadline: DispatchTime.now() + 8.0) {
//            DismissProgressHud()
//            
////            let vc = ReportVC.instantiate(fromAppStoryboard: .Assessment)
////            vc.str_reportLink = self.webView_iPad.accessibilityValue ?? ""
////            self.navigationController?.pushViewController(vc, animated: true)
//        }
        
//        DispatchQueue.main.asyncAfter(deadline: .now() + 5.0) {
//            self.exportToPDF()
//        }
        
        // Keep checking until the page is fully loaded
        waitUntilJSRendered(in: webView) { [weak self] in
            guard let self = self else { return }
            print("📄 Page fully loaded, exporting PDF...")
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 5.0) {
                self.exportToPDF()
            }
        }
    }
    
    private func waitUntilJSRendered(in webView: WKWebView, completion: @escaping () -> Void) {
        let js = """
        (function() {
            if (document.readyState !== 'complete') {
                return false;
            }
            // Check if DOM size has stabilized (for JS-rendered content)
            var body = document.body;
            var html = document.documentElement;
            var height = Math.max(body.scrollHeight, body.offsetHeight,
                                  html.clientHeight, html.scrollHeight, html.offsetHeight);
            
            if (window.__lastHeight === height) {
                return true; // Height hasn't changed → assume rendering is done
            }
            window.__lastHeight = height;
            return false;
        })();
        """

        webView_iPad.evaluateJavaScript(js) { result, _ in
            if let isReady = result as? Bool, isReady {
                print("✅ JS rendering finished")
                completion()
            } else {
                // Retry after short delay
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                    self.waitUntilJSRendered(in: webView, completion: completion)
                }
            }
        }
    }
    

   // Helper for showing error messages
   func showError(_ message: String) {
       DispatchQueue.main.async {
           let alert = UIAlertController(title: "Error", message: message, preferredStyle: .alert)
           alert.addAction(UIAlertAction(title: "OK", style: .default))
           self.present(alert, animated: true)
       }
   }
    
    // MARK: - Export to PDF
    // MARK: - Export to PDF with Pagination
//    func exportToPDF() {
//        let patientName = "John_Doe_\(Int(Date().timeIntervalSince1970))"
//        let fileName = "\(patientName)_SaNaaY_Report.pdf"
//        
//        webView_iPad.exportAsMultipagePDF(fileName: fileName, completion: { fileURL in
//            guard let fileURL = fileURL else { return }
//            DismissProgressHud()
//            let activityVC = UIActivityViewController(activityItems: ["SaaNay Report", fileURL], applicationActivities: nil)
//            self.present(activityVC, animated: true)
//        })
//        
//    }

    func exportToPDF() {
        let config = WKPDFConfiguration()
        
        self.webView_iPad.createPDF(configuration: config) { result in
            switch result {
            case .success(let data):
                // Save PDF in Documents
                let docPath = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
                let fileURL = docPath.appendingPathComponent(self.str_pdf_name)

                do {
                    
                    // ✅ Remove old file if exists
                    if FileManager.default.fileExists(atPath: fileURL.path) {
                        try FileManager.default.removeItem(at: fileURL)
                        print("🗑 Old PDF removed: \(fileURL)")
                    }
                    
                    
                    try data.write(to: fileURL)
                    print("✅ PDF Saved at: \(fileURL)")
                    self.moveReportScreen(pdf_fileURL: fileURL)
                    
                } catch {
                    print("❌ Failed to save PDF: \(error.localizedDescription)")
                    Utils.showAlertOkController(title: "", message: "Failed to load PDF", buttons: ["Ok"]) { success in
                    }
                }

            case .failure(let error):
                print("❌ Failed to create PDF: \(error.localizedDescription)")
                Utils.showAlertOkController(title: "", message: "Failed to load PDF", buttons: ["Ok"]) { success in
                }
            }
        }
    }
    
    func moveReportScreen(pdf_fileURL: URL? = nil) {
        DismissProgressHud()
//        if let url = pdf_fileURL {
//            documentInteractionController = UIDocumentInteractionController(url: url)
//            documentInteractionController?.delegate = self
//            documentInteractionController?.presentPreview(animated: true)
//        }
        
        let vc = ReportVC.instantiate(fromAppStoryboard: .Assessment)
        vc.documentURL = pdf_fileURL
        vc.str_reportLink = pdf_fileURL?.absoluteString ?? ""
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
    // Required delegate method
        func documentInteractionControllerViewControllerForPreview(_ controller: UIDocumentInteractionController) -> UIViewController {
            return self
        }
    
    func safariViewControllerDidFinish(_ controller: SFSafariViewController) {
        controller.dismiss(animated: true, completion: nil)
    }

    
    func AlertDeletePatient(patient_id: String) {
        let alert = UIAlertController.init(title: "Delete Patient", message: "", preferredStyle: UIAlertController.Style.alert)
        
        let attributedMessage = NSMutableAttributedString(string: "\nAre you sure, you want to delete this patient?", attributes: [NSAttributedString.Key.font: UIFont.AppFontMedium(16)])
        alert.setValue(attributedMessage, forKey: "attributedMessage")
        
        let actionCancel = UIAlertAction.init(title: "No", style: UIAlertAction.Style.cancel, handler: { (action) in
            self.dismiss(animated: true)
        })
        
        let actionOK = UIAlertAction.init(title: "Yes", style: UIAlertAction.Style.destructive, handler: { (action) in
            self.callAPIforDeletePatient(patientid: patient_id)
        })
        
        alert.addAction(actionOK)
        alert.addAction(actionCancel)
        self.present(alert, animated: true, completion: nil)
        for textfield: UIView in (alert.textFields ?? [])! {
            let container: UIView = textfield.superview!
            let effectView: UIView = container.superview!.subviews[0]
            container.backgroundColor = UIColor.clear
            effectView.removeFromSuperview()
        }
    }
    
    func callAPIforDeletePatient(patientid: String) {
        if Connectivity.isConnectedToInternet {
            ShowProgressHud(message: AppMessage.plzWait)
            
            let urlString = BASE_URL +  APIEndpoints.DeletePatientInfo.rawValue
            
            let param = ["patient_id": patientid] as [String : Any]
            
            
            Alamofire.request(urlString, method: .post, parameters: param, encoding:URLEncoding.default, headers: Utils.apiCallHeaders).validate().responseJSON(queue: DispatchQueue.main, options: JSONSerialization.ReadingOptions.allowFragments)  { [weak self] response in
                guard let `self` = self else {
                    return
                }
                switch response.result {
                case .success(let value):
                    print(response)
                    guard let dicResponse = (value as? [String: Any]) else {
                        DispatchQueue.main.async(execute: {
                            DismissProgressHud()
                        })
                        return
                    }
                    
                    if dicResponse["status"] as? String == "error" {
                        DispatchQueue.main.async(execute: {
                            DismissProgressHud()
                            Utils.showAlert(withMessage: dicResponse["message"] as? String ?? "Something went wrong, please try again")
                        })
                        return
                    }
                    
                    let str_status = dicResponse["status"] as? String ?? ""
                    if str_status == "success" {
                        if let indx = self.arr_Data.firstIndex(where: { dic_patient in
                            return (dic_patient?.patient_id ?? "") == patientid
                        }) {
                            self.arr_Data.remove(at: indx)
                        }
                        self.tbl_view.reloadData()
                        
                    }
                    
                    DispatchQueue.main.async(execute: {
                        DismissProgressHud()
                    })
                    
                case .failure(let error):
                    print(error)
                    Utils.showAlertOkController(title: "", message: error.localizedDescription, buttons: ["Ok"]) { success in
                    }
                }
                DispatchQueue.main.async(execute: {
                    DismissProgressHud()
                })
            }
        } else {
            Utils.showAlertOkController(title: "", message: AppMessage.no_internet, buttons: ["Ok"]) { success in
            }
        }
    }
}



extension WKWebView {
    
    func exportAsMultipagePDF(fileName: String, completion: @escaping (URL?) -> Void) {
            // Ensure web content is fully loaded & layout complete
            self.evaluateJavaScript("document.body.scrollHeight") { result, error in
                guard let scrollHeight = result as? CGFloat, error == nil else {
                    completion(nil)
                    return
                }

                let printFormatter = self.viewPrintFormatter()
                let renderer = UIPrintPageRenderer()
                renderer.addPrintFormatter(printFormatter, startingAtPageAt: 0)

                // A4 @ 72 DPI
                let pageWidth: CGFloat = 595.2
                let pageHeight: CGFloat = 841.8
                let pageFrame = CGRect(x: 0, y: 0, width: pageWidth, height: pageHeight)

                renderer.setValue(NSValue(cgRect: pageFrame), forKey: "paperRect")
                renderer.setValue(NSValue(cgRect: pageFrame), forKey: "printableRect")

                // 🔑 Force renderer to know how tall content is
                let contentHeight = scrollHeight * (pageWidth / self.scrollView.contentSize.width)
                let pageCount = Int(ceil(contentHeight / pageHeight))

                let pdfData = NSMutableData()
                UIGraphicsBeginPDFContextToData(pdfData, .zero, nil)

                for pageIndex in 0..<pageCount {
                    UIGraphicsBeginPDFPage()
                    renderer.drawPage(at: pageIndex, in: UIGraphicsGetPDFContextBounds())
                }

                UIGraphicsEndPDFContext()

                let docsURL = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
                let pdfURL = docsURL.appendingPathComponent(fileName)

                do {
                    try pdfData.write(to: pdfURL, options: .atomic)
                    completion(pdfURL)
                } catch {
                    print("❌ Error writing PDF: \(error)")
                    completion(nil)
                }
            }
        }
    
//    func exportAsMultipagePDF(fileName: String, completion: @escaping (URL?) -> Void) {
//        let printFormatter = self.viewPrintFormatter()
//        printFormatter.perPageContentInsets = .zero
//        printFormatter.drawsBackgrounds = true   // ✅ show background colors/images
//
//        let renderer = UIPrintPageRenderer()
//        renderer.addPrintFormatter(printFormatter, startingAtPageAt: 0)
//
//        // A4 size @ 72 DPI
//        let pageWidth: CGFloat = 595.2
//        let pageHeight: CGFloat = 841.8
//        let pageFrame = CGRect(x: 0, y: 0, width: pageWidth, height: pageHeight)
//
//        renderer.setValue(NSValue(cgRect: pageFrame), forKey: "paperRect")
//        renderer.setValue(NSValue(cgRect: pageFrame), forKey: "printableRect")
//
//        let pdfData = NSMutableData()
//        UIGraphicsBeginPDFContextToData(pdfData, .zero, nil)
//
//        for pageIndex in 0..<renderer.numberOfPages {
//            UIGraphicsBeginPDFPage()
//            renderer.drawPage(at: pageIndex, in: UIGraphicsGetPDFContextBounds())
//        }
//
//        UIGraphicsEndPDFContext()
//
//        let docsURL = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
//        let pdfURL = docsURL.appendingPathComponent(fileName)
//
//        do {
//            try pdfData.write(to: pdfURL, options: .atomic)
//            completion(pdfURL)
//        } catch {
//            print("❌ Error writing PDF: \(error)")
//            completion(nil)
//        }
//    }
}

class PDFGenerator {
    static func exportMultipagePDF(from webView: WKWebView, fileName: String, completion: @escaping (URL?) -> Void) {
        
        let printFormatter = webView.viewPrintFormatter()
        let renderer = UIPrintPageRenderer()
        renderer.addPrintFormatter(printFormatter, startingAtPageAt: 0)

        // A4 size at 72 DPI
        let pageWidth: CGFloat = 595.2
        let pageHeight: CGFloat = 841.8
        let pageFrame = CGRect(x: 0, y: 0, width: pageWidth, height: pageHeight)

        // Paper & printable rect → full A4, no margins (like Android NO_MARGINS)
        renderer.setValue(NSValue(cgRect: pageFrame), forKey: "paperRect")
        renderer.setValue(NSValue(cgRect: pageFrame), forKey: "printableRect")

        let pdfData = NSMutableData()
        UIGraphicsBeginPDFContextToData(pdfData, .zero, nil)

        for pageIndex in 0 ..< renderer.numberOfPages {
            UIGraphicsBeginPDFPage()
            renderer.drawPage(at: pageIndex, in: UIGraphicsGetPDFContextBounds())
        }

        UIGraphicsEndPDFContext()

        // Save file
        let docsURL = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
        let pdfURL = docsURL.appendingPathComponent(fileName)

        do {
            try pdfData.write(to: pdfURL, options: .atomic)
            completion(pdfURL)
        } catch {
            print("❌ Error saving PDF: \(error)")
            completion(nil)
        }
    }
}
