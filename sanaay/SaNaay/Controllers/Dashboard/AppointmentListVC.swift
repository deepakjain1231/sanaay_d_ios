//
//  AppointmentListVC.swift
//  SaNaaY_D
//
//  Created by DEEPAK JAIN on 08/10/24.
//

import UIKit
import WebKit

class AppointmentListVC: UIViewController, WKNavigationDelegate, WKUIDelegate {

    var arr_OpenIndx = [Int]()
    var arr_Data = [PatientListDataResponse?]()

    @IBOutlet weak var view_NoData: UIView!
    @IBOutlet weak var tbl_View: UITableView!
    @IBOutlet weak var webView_iPad: WKWebView!
    @IBOutlet weak var btn_segment: UISegmentedControl!
    
    var str_pdf_name = ""
    private let viewModel: RegisterViewModel = RegisterViewModel()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        // Do any additional setup after loading the view.
        self.view_NoData.isHidden = true
        
        if #available(iOS 15.0, *) {
            self.tbl_View.sectionHeaderTopPadding = 0
        } else {
            // Fallback on earlier versions
        }
        
        //Register Table Cell
        self.tbl_View.register(nibWithCellClass: AppointmentListTableCell.self)
        //=================================================//
        
        self.callAPIforGetAppointmentList(str_filter: "0")
    }
    
    
    func callAPIforGetAppointmentList(str_filter: String) {
        if Connectivity.isConnectedToInternet {
            ShowProgressHud(message: AppMessage.plzWait)
            
            let params = ["filter": str_filter]
            
            self.viewModel.getAppointmentList_API(body: params, endpoint: APIEndpoints.AppointmentList) { status, result, error in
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
                        self.view_NoData.isHidden = self.arr_Data.count == 0 ? false : true
                        self.tbl_View.reloadData()
                        
                    }
                    else {
                        guard let msgg = result?.message else {
                            return
                        }
                        self.arr_Data.removeAll()
                        self.tbl_View.reloadData()
                        self.view_NoData.isHidden = false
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
    
    
    @IBAction func btn_segment_action(_ sender: UISegmentedControl) {
        debugPrint(sender.selectedSegmentIndex)
        self.callAPIforGetAppointmentList(str_filter: "\(sender.selectedSegmentIndex)")
    }
    

    /*
    // MARK: - Navigation

    // In a storyboard-based application, you will often want to do a little preparation before navigation
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        // Get the new view controller using segue.destination.
        // Pass the selected object to the new view controller.
    }
    */
    
    //MARK: - WEB VIEW DELEGATE
    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {

//        DispatchQueue.main.asyncAfter(deadline: DispatchTime.now() + 8.0) {
//            DismissProgressHud()
//            
//            let vc = ReportVC.instantiate(fromAppStoryboard: .Assessment)
//            vc.str_reportLink = self.webView_iPad.accessibilityValue ?? ""
//            self.navigationController?.pushViewController(vc, animated: true)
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
        let vc = ReportVC.instantiate(fromAppStoryboard: .Assessment)
        vc.documentURL = pdf_fileURL
        vc.str_reportLink = pdf_fileURL?.absoluteString ?? ""
        self.navigationController?.pushViewController(vc, animated: true)
    }

    
    //MARK: - UIButton Action
    @IBAction func btn_Back_Action(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
}


//MARK: - UITableView Delegste Datasourcr Method
extension AppointmentListVC: UITableViewDelegate, UITableViewDataSource {

    func numberOfSections(in tableView: UITableView) -> Int {
        return 1
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return self.arr_Data.count
    }
    
    func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        return UIView()
    }
    
    func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        return 8
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withClass: AppointmentListTableCell.self, for: indexPath)
        cell.selectionStyle = .none
        
        let dicDetail = self.arr_Data[indexPath.row]
        cell.lbl_Name.text = dicDetail?.patient_name ?? ""
        cell.lbl_Time.text = dicDetail?.appointment_time ?? ""
        cell.lbl_Date.text = dicDetail?.appointment_date ?? ""
        cell.btn_viewReport.isHidden = (dicDetail?.report_link ?? "") == "" ? true : false
        
        if let indx = self.arr_OpenIndx.firstIndex(where: { int_indx in
            return int_indx == indexPath.row
        }) {
            cell.view_ButtonBG.isHidden = false
            cell.constraint_view_ButtonBG_Top.constant = 18
            cell.constraint_view_ButtonBG_Height.constant = 45
        }
        else {
            cell.view_ButtonBG.isHidden = true
            cell.constraint_view_ButtonBG_Top.constant = 8
            cell.constraint_view_ButtonBG_Height.constant = 0
        }
        
        
        cell.didTappedonReschedule = { (sender) in
            let vc = ScheduleAppoinmentVC.instantiate(fromAppStoryboard: .Dashboard)
            vc.dic_response = dicDetail
            vc.screenForm = .rescheduleAppointment
            self.navigationController?.pushViewController(vc, animated: true)
        }
        
        cell.didTappedonViewReport = { (sender) in
            let str_Vikriti = self.arr_Data[indexPath.row]?.vikriti ?? ""
            let str_report = self.arr_Data[indexPath.row]?.report_link ?? ""
            //str_report = str_report.replacingOccurrences(of: "ViewResult", with: "ViewResultios")//Temp added
            
            if str_Vikriti != "" {
                if str_report != "" {
                    
                    let arr_pdfname = str_report.components(separatedBy: "/")
                    self.str_pdf_name = "sanaay_d_report_\(arr_pdfname.last ?? "1").pdf"
                    
                    ShowProgressHud(message: AppMessage.plzWait)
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
        
        
        return cell
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return UITableView.automaticDimension
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        if let indx = self.arr_OpenIndx.firstIndex(where: { int_indx in
            return int_indx == indexPath.row
        }) {
            self.arr_OpenIndx.remove(at: indx)
        }
        else {
            self.arr_OpenIndx.append(indexPath.row)
        }
        self.tbl_View.reloadRows(at: [indexPath], with: .fade)
    }
    
}
