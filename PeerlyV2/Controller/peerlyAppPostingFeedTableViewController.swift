//
//  peerlyAppPostingFeedTableViewController.swift
//  PeerlyV2
//  Created by Shayan Bhatti on 2024-07-17.
//

import UIKit
import Firebase
import FirebaseCore
import FirebaseFirestore
import FirebaseAuth
import FirebaseStorage
import SwiftKeychainWrapper
import Swift

class peerlyAppPostingFeedTableViewController: UITableViewController {
    @IBOutlet weak var coursesFilterButton: UIButton!
    var currentUserImgURL: String!
    var posts = [Post]()
    var selectedPost: Post!
    var coursesList = [String]()
    var currentCourseTarget = "All Courses"
    
   
    var spaceBetweenCellSections = 10.0
    override func viewDidLoad() {
        super.viewDidLoad()
        self.navigationItem.leftBarButtonItem = nil
        
        navigationController?.navigationBar.barTintColor = UIColor.feedNavBarColour
        self.navigationItem.setHidesBackButton(true, animated: true)
        //navigationController?.navigationBar.prefersLargeTitles = true
        let label = UILabel()
        label.textColor = UIColor.black
        label.font = UIFont(name: "Futura Bold", size: 22)
        label.text = "What We're Solving";
        self.navigationItem.leftBarButtonItem = UIBarButtonItem.init(customView: label)
        let backButton = UIBarButtonItem(title: " ", style: .plain, target: nil, action: nil)
            navigationItem.backBarButtonItem = backButton
        
        
        //self.navigationController?.navigationBar.titleTextAttributes = [NSAttributedString.Key.font: UIFont(name: "Arial", size: 30)!]


        /*navigationItem.leftBarButtonItem = UIBarButtonItem(title: "Sign Out", style: .plain, target: self, action: #selector(signOut))*/
        getUserData()
        getPosts()
        // Uncomment the following line to preserve selection between presentations
        // self.clearsSelectionOnViewWillAppear = false
        // Uncomment the following line to display an Edit button in the navigation bar for this view controller.
        // self.navigationItem.rightBarButtonItem = self.editButtonItem
    }
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        getPosts()
    }
    
    
    // MARK: - Table view data source
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        switch segue.identifier {
        case "toAnswers"?:
            let destination = segue.destination as! AnswerTableViewController
            destination.post = self.selectedPost
            destination.currentCourseTarget = currentCourseTarget
        default:
            return
        }
    }
    func getUserData(){
        let userUid = KeychainWrapper.standard.string(forKey: "KEY_UID")
        
        Database.database().reference().child("users").child(userUid!).observe(DataEventType.value, with: { snapshot in
            if let postDict = snapshot.value as? [String : AnyObject] {
                    self.currentUserImgURL = (postDict["userProfilePicture"] as! String)
                    self.tableView.reloadData()
                    }
          })
        Database.database().reference().child("users").child(userUid!).child("courses").observeSingleEvent(of: .value) { (snapshot) in
            guard let coursesDict = snapshot.value as? [String: Any],
                  let coursesArray = coursesDict["courses"] as? [String] else {
                return
            }
            
            self.coursesList = coursesArray
            self.tableView.reloadData()
            self.setPopupButton(self.coursesList)
        }
           //.child("users").child(userUid!).child("courses").setValue(["courses": userCourses]  as [String : Any])
               
           
                
        }
    func setPopupButton(_ courseList: [String]){
        var menuItems = [UIAction]()
                let optionClosure = { (action: UIAction) in
                    self.coursesFilterButton.setTitle(action.title, for: .normal)
                    self.currentCourseTarget = action.title
                    self.getPosts()
                }
                
        menuItems.append(UIAction(title: "All Courses", state: .off, handler: optionClosure))
        for course in courseList{
            switch course{
            case "Math":
                menuItems.append(UIAction(title: "Math", state: .off, handler: optionClosure))
            case "English":
                menuItems.append(UIAction(title: "English", state: .off, handler: optionClosure))
            case "Physics":
                menuItems.append(UIAction(title: "Physics", state: .off, handler: optionClosure))
            case "Chemistry":
                menuItems.append(UIAction(title: "Chemistry", state: .off, handler: optionClosure))
            case "Biology":
                menuItems.append(UIAction(title: "Biology", state: .off, handler: optionClosure))
            case "Computer Science":
                menuItems.append(UIAction(title: "Computer Science", state: .off, handler: optionClosure))
            case "Business":
                menuItems.append(UIAction(title: "Business", state: .off, handler: optionClosure))
            case "Arts":
                menuItems.append(UIAction(title: "Arts", state: .off, handler: optionClosure))
            case "French":
                menuItems.append(UIAction(title: "French", state: .off, handler: optionClosure))
            case "Social Sciences":
                menuItems.append(UIAction(title: "Social Sciences", state: .off, handler: optionClosure))
            default:
                menuItems.append(UIAction(title: "C or W Studies", state: .off, handler: optionClosure))
            }
        }
                
                // Set up the UIMenu with the menu items
                let menu = UIMenu(title: "", children: menuItems)
                
                // Assign the menu to the button
        coursesFilterButton.menu = menu
        coursesFilterButton.showsMenuAsPrimaryAction = true
        coursesFilterButton.changesSelectionAsPrimaryAction = false
                
                // Set the initial title to prompt the user
        coursesFilterButton.setTitle("All Courses", for: .normal)
        
        }
    func getPosts(){
        print(self.currentCourseTarget)
        if self.currentCourseTarget == "All Courses"{
            Database.database().reference().child("textPosts").observeSingleEvent(of: .value) { (snapshot) in
                guard let snapshot = snapshot.children.allObjects as? [DataSnapshot] else { return }
                self.posts.removeAll()
                for data in snapshot.reversed() {
                    guard let postDict = data.value as? Dictionary<String, AnyObject> else {return}
                    let post = Post(postKey: data.key, postData: postDict)
                    self.posts.append(post)
                }
                self.tableView.reloadData()
            }
        }else{
            Database.database().reference().child("specificTextPosts").child(self.currentCourseTarget).observeSingleEvent(of: .value) { (snapshot) in
                guard let snapshot = snapshot.children.allObjects as? [DataSnapshot] else { return }
                self.posts.removeAll()
                for data in snapshot.reversed() {
                    guard let postDict = data.value as? Dictionary<String, AnyObject> else {return}
                    let post = Post(postKey: data.key, postData: postDict)
                    self.posts.append(post)
                }
                self.tableView.reloadData()
            }
            
        }
       /* Database.database().reference().child("path_to_your_child_node").observeSingleEvent(of: .value, with: { snapshot in
            // Count the number of child nodes
            let count = snapshot.childrenCount
            print("Number of entries: \(count)")
        }) { error in
            print("Error counting data: \(error.localizedDescription)")
        }*/
    }
    
    /*refHandle = postRef.observe(DataEventType.value, with: { snapshot in
     // ...String
   })*/
    override func numberOfSections(in tableView: UITableView) -> Int {
        // #warning Incomplete implementation, return the number of sections
        return 1 + posts.count
    }

    override func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        // #warning Incomplete implementation, return the number of rows
        return 1
    }

    
    override func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        
        
        if indexPath.section == 0{
            if let cell = tableView.dequeueReusableCell(withIdentifier: "shareYourQuestionsCell") as? shareYourQuestionsCell{
                if currentUserImgURL != nil{
                    cell.makePostCell(userImgURL: currentUserImgURL)
                    
                }
                return cell
            }
        }
        
        guard let cell = tableView.dequeueReusableCell(withIdentifier: "QuestionPostCell") as? QuestionPostCell else {
            return UITableViewCell()}
        
        
        cell.makeCell(post: posts[indexPath.section - 1]/*,currentUserImgURL*/)
        return cell
    }
    override func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        return spaceBetweenCellSections/2
    }
    override func tableView(_ tableView: UITableView, heightForFooterInSection section: Int) -> CGFloat {
        return spaceBetweenCellSections/2

    }
    
    
    @objc func signOut (_ sender: AnyObject) {
        KeychainWrapper.standard.removeObject(forKey: "KEY_UID")
        do {
            try Auth.auth().signOut()
        } catch let signOutError as NSError {
            print("Error signing out: %@", signOutError)
        }
        dismiss(animated: true, completion: nil)
    }
    
    /*@IBAction func toCreatePost (_ sender: Any) {
    performSegue(withIdentifier: "toCreatePost", sender: nil)
}*/
    
    @IBAction func sharebuttonispressed(_ sender: Any) {
        performSegue(withIdentifier: "toCreatePost", sender: nil)
    }
    @IBAction func reloadButtonisPressed(_ sender: Any) {
        getPosts()
    }
    
    @IBAction func answerButtonPressed(_ sender: AnyObject) {
        let buttonPosition = sender.convert(CGPoint.zero, to: tableView)
        let indexPath: IndexPath? = tableView.indexPathForRow(at: buttonPosition)
        
        if indexPath!.section > 0 {
            selectedPost = posts[indexPath!.section - 1] // Adjust index for special first section
                performSegue(withIdentifier: "toAnswers", sender: nil)
            }
    }
    
   
    
    /*
    // Override to support conditional editing of the table view.
    override func tableView(_ tableView: UITableView, canEditRowAt indexPath: IndexPath) -> Bool {
        // Return false if you do not want the specified item to be editable.
        return true
    }
    */

    /*
    // Override to support editing the table view.
    override func tableView(_ tableView: UITableView, commit editingStyle: UITableViewCell.EditingStyle, forRowAt indexPath: IndexPath) {
        if editingStyle == .delete {
            // Delete the row from the data source
            tableView.deleteRows(at: [indexPath], with: .fade)
        } else if editingStyle == .insert {
            // Create a new instance of the appropriate class, insert it into the array, and add a new row to the table view
        }    
    }
    */

    /*
    // Override to support rearranging the table view.
    override func tableView(_ tableView: UITableView, moveRowAt fromIndexPath: IndexPath, to: IndexPath) {

    }
    */

    /*
    // Override to support conditional rearranging of the table view.
    override func tableView(_ tableView: UITableView, canMoveRowAt indexPath: IndexPath) -> Bool {
        // Return false if you do not want the item to be re-orderable.
        return true
    }
    */

    /*
    // MARK: - Navigation

    // In a storyboard-based application, you will often want to do a little preparation before navigation
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        // Get the new view controller using segue.destination.
        // Pass the selected object to the new view controller.
    }
    */

}
