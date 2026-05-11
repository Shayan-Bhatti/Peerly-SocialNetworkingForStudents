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

class InboxViewController: UITableViewController {
    var currentUserImgURL: String!
    var posts = [Post]()
    var selectedPost: Post!
    var coursesList = [String]()
    var currentCourseTarget = "My Courses"
    var postIds = [String]()
    var ansNumList = [String]()
    
    
    var spaceBetweenCellSections = 10.0
    override func viewDidLoad() {
        super.viewDidLoad()
        navigationController?.navigationBar.barTintColor = UIColor.feedNavBarColour
        self.navigationItem.setHidesBackButton(true, animated: true)
        //navigationController?.navigationBar.prefersLargeTitles = true
        let label = UILabel()
        label.textColor = UIColor.black
        label.font = UIFont(name: "Futura Bold", size: 30)
        label.text = "Inbox";
        self.navigationItem.leftBarButtonItem = UIBarButtonItem.init(customView: label)
        let backButton = UIBarButtonItem(title: " ", style: .plain, target: nil, action: nil)
        navigationItem.backBarButtonItem = backButton
        
        
        //self.navigationController?.navigationBar.titleTextAttributes = [NSAttributedString.Key.font: UIFont(name: "Arial", size: 30)!]
        
        
        /*navigationItem.leftBarButtonItem = UIBarButtonItem(title: "Sign Out", style: .plain, target: self, action: #selector(signOut))*/
        getUserData()
        //getPosts()
        
        // Uncomment the following line to preserve selection between presentations
        // self.clearsSelectionOnViewWillAppear = false
        // Uncomment the following line to display an Edit button in the navigation bar for this view controller.
        // self.navigationItem.rightBarButtonItem = self.editButtonItem
    }
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        //getPosts()
        checkForUpdates()
    }
    
    
    // MARK: - Table view data source
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        switch segue.identifier {
        case "toAnswers"?:
            let destination = segue.destination as! AnswerTableViewController
            destination.post = self.selectedPost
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
        
    }
    func checkForUpdates() {
        print("in")
        let userUid = KeychainWrapper.standard.string(forKey: "KEY_UID")
        
        
        let postIDsRef = Database.database().reference().child("users").child(userUid!).child("postIDs")
        let answerNumsRef = Database.database().reference().child("users").child(userUid!).child("answerNumsList")
        
        
        // Use dispatch group to wait for both Firebase fetches
        let dispatchGroup = DispatchGroup()
        
        var postIdsArray: [String] = []
        var ansNumArray: [String] = []
        
        dispatchGroup.enter()
        postIDsRef.observeSingleEvent(of: .value) { snapshot in
            if let postIdsDict = snapshot.value as? [String: Any],
               let postIds = postIdsDict["postIDs"] as? [String] {
                postIdsArray = postIds
            }
            dispatchGroup.leave()
        }
        
        dispatchGroup.enter()
        answerNumsRef.observeSingleEvent(of: .value) { snapshot in
            if let ansListDict = snapshot.value as? [String: Any],
               let ansNums = ansListDict["answerNumsList"] as? [String] {
                ansNumArray = ansNums
            }
            dispatchGroup.leave()
        }
        
        dispatchGroup.notify(queue: .main) {
            // Update your properties and UI once both fetches are complete
            self.postIds = postIdsArray
            self.ansNumList = ansNumArray
            self.tableView.reloadData()
            
            if self.ansNumList.count == 0{
                return
            }
            
            for i in 0...(self.ansNumList.count-1) {
             print("ai")
                Database.database().reference().child("textPosts").child(self.postIds[i]).child("answersNum").observe(DataEventType.value, with: { snapshot in
                    if let currentAnswerNum = snapshot.value as? Int {
                        
                        if self.ansNumList[i] != String(currentAnswerNum){
                            
                            self.ansNumList[i] = String(currentAnswerNum)
                            Database.database().reference().child("users").child(userUid!).child("answerNumsList").setValue(["answerNumsList": self.ansNumList]  as [String : Any])
                            Database.database().reference().child("textPosts").child(self.postIds[i]).observeSingleEvent(of: .value) { (snapshot) in
                                guard let postDict = snapshot.value as? [String: AnyObject] else {
                                    print("Post not found or data format incorrect")
                                    return
                                }
                                
                                
                                let post = Post(postKey: snapshot.key, postData: postDict)
                                self.posts.insert(post, at:0)  // Add the fetched post to the list
                                print(self.posts)
                                
                                self.tableView.reloadData()  // Reload the table view to reflect the new data
                            }
                            
                        }
                        
                    }
                    
                    /*Database.database().reference().child("users").child(userUid!).observe(DataEventType.value, with: { snapshot in
                     if let postDict = snapshot.value as? [String : AnyObject] {
                     self.currentUserImgURL = (postDict["userProfilePicture"] as! String)
                     self.tableView.reloadData()
                     }*/
                }
                )}
         
           
            
            
        }
        
        
    }
    
    
    
   
     
     /*refHandle = postRef.observe(DataEventType.value, with: { snapshot in
      // ...String
      })*/
     override func numberOfSections(in tableView: UITableView) -> Int {
     // #warning Incomplete implementation, return the number of sections
     posts.count
     }
     
     override func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
     // #warning Incomplete implementation, return the number of rows
     return 1
     }
     
     
     override func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
     
     
     guard let cell = tableView.dequeueReusableCell(withIdentifier: "QuestionPostCell") as? QuestionPostCell else {
     return UITableViewCell()}
     
     
     cell.makeCell(post: posts[indexPath.section]/*,currentUserImgURL*/)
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
    
     
     @IBAction func answerButtonPressed(_ sender: AnyObject) {
     let buttonPosition = sender.convert(CGPoint.zero, to: tableView)
     let indexPath: IndexPath? = tableView.indexPathForRow(at: buttonPosition)
     
     selectedPost = posts[(indexPath?.row)!]
     performSegue(withIdentifier: "toAnswers", sender: nil)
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
